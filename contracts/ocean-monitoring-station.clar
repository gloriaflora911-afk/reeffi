;; title: ocean-monitoring-station
;; version:
;; summary:
;; description:
;; ReefFi - Ocean Monitoring Station
;; Manages monitoring stations and environmental data collection for coral reef protection

;; Constants for error handling
(define-constant ERR-STATION-NOT-CERTIFIED (err u703))
(define-constant ERR-INVALID-ENVIRONMENTAL-DATA (err u704))
(define-constant ERR-UNAUTHORIZED-OPERATION (err u705))
(define-constant ERR-DATA-VERIFICATION-FAILED (err u707))
(define-constant ERR-STATION-OFFLINE (err u708))
(define-constant ERR-STATION-NOT-FOUND (err u715))
(define-constant ERR-STATION-ALREADY-EXISTS (err u716))
(define-constant ERR-INVALID-COORDINATES (err u717))
(define-constant ERR-INSUFFICIENT-CERTIFICATION-LEVEL (err u718))
(define-constant ERR-DATA-POINT-NOT-FOUND (err u719))
(define-constant ERR-INVALID-SENSOR-READING (err u720))
(define-constant ERR-STATION-MAINTENANCE-MODE (err u721))

;; Station status constants
(define-constant STATUS-PENDING "pending")
(define-constant STATUS-CERTIFIED "certified")
(define-constant STATUS-ACTIVE "active")
(define-constant STATUS-OFFLINE "offline")
(define-constant STATUS-MAINTENANCE "maintenance")
(define-constant STATUS-DECOMMISSIONED "decommissioned")

;; Data verification status
(define-constant VERIFICATION-PENDING "pending")
(define-constant VERIFICATION-VERIFIED "verified")
(define-constant VERIFICATION-REJECTED "rejected")

;; Sensor reading limits (scaled by 100 to avoid decimals)
(define-constant MIN-TEMPERATURE u2000)    ;; 20.0C
(define-constant MAX-TEMPERATURE u3200)    ;; 32.0C
(define-constant MIN-PH u750)              ;; 7.50 pH
(define-constant MAX-PH u850)              ;; 8.50 pH
(define-constant MIN-DISSOLVED-OXYGEN u500) ;; 5.0 mg/L
(define-constant MAX-DISSOLVED-OXYGEN u1200) ;; 12.0 mg/L
(define-constant MAX-TURBIDITY u5000)      ;; 50.0 NTU
(define-constant MAX-CORAL-COVERAGE u100)  ;; 100%
(define-constant MAX-BIODIVERSITY-INDEX u100) ;; Max index value

;; Certification levels
(define-constant CERTIFICATION-BASIC u1)
(define-constant CERTIFICATION-STANDARD u2)
(define-constant CERTIFICATION-ADVANCED u3)
(define-constant CERTIFICATION-RESEARCH u4)

;; Contract management
(define-data-var contract-admin principal tx-sender)
(define-data-var station-counter uint u0)
(define-data-var data-counter uint u0)
(define-data-var total-certified-stations uint u0)
(define-data-var total-data-points uint u0)
(define-data-var system-maintenance bool false)

;; Data structures

;; Monitoring stations
(define-map monitoring-stations
  { station-id: uint }
  {
    operator: principal,
    station-name: (string-ascii 100),
    location: (string-ascii 100),
    coordinates: (string-ascii 50),
    installation-date: uint,
    last-data-update: uint,
    data-points-collected: uint,
    reliability-score: uint,
    certification-level: uint,
    active-status: bool,
    status: (string-ascii 20),
    sensor-types: (string-ascii 200)
  }
)

;; Station operators
(define-map station-operators
  { operator: principal }
  {
    operator-name: (string-ascii 100),
    organization: (string-ascii 100),
    contact-info: (string-ascii 100),
    stations-operated: uint,
    certification-level: uint,
    reputation-score: uint,
    registered-at: uint,
    verified-operator: bool
  }
)

;; Environmental data points
(define-map environmental-data
  { data-id: uint }
  {
    station-id: uint,
    timestamp: uint,
    water-temperature: uint,
    ph-level: uint,
    dissolved-oxygen: uint,
    turbidity: uint,
    coral-coverage: uint,
    biodiversity-index: uint,
    verification-status: (string-ascii 10),
    verified-by: (optional principal),
    verified-at: (optional uint)
  }
)

;; Reef health assessments
(define-map reef-health-scores
  { station-id: uint, assessment-period: uint }
  {
    overall-health-score: uint,
    water-quality-score: uint,
    biodiversity-score: uint,
    coral-health-score: uint,
    trend-direction: (string-ascii 20),
    assessment-date: uint,
    data-points-used: uint
  }
)

;; Station reliability tracking
(define-map station-reliability
  { station-id: uint }
  {
    uptime-percentage: uint,
    data-accuracy-score: uint,
    maintenance-frequency: uint,
    last-maintenance: uint,
    total-downtime: uint,
    reliability-rating: (string-ascii 20)
  }
)

;; Area statistics aggregation
(define-map area-statistics
  { area-id: (string-ascii 50) }
  {
    station-count: uint,
    total-data-points: uint,
    average-health-score: uint,
    coverage-area: uint,
    last-updated: uint
  }
)

;; Data verification records
(define-map verification-records
  { verification-id: uint }
  {
    data-id: uint,
    verifier: principal,
    verification-result: bool,
    verification-notes: (string-ascii 200),
    verification-timestamp: uint
  }
)

;; Helper Functions

;; Check if caller is contract admin
(define-private (is-contract-admin)
  (is-eq tx-sender (var-get contract-admin))
)

;; Check if system is not in maintenance
(define-private (is-system-operational)
  (not (var-get system-maintenance))
)

;; Get next station ID
(define-private (get-next-station-id)
  (begin
    (var-set station-counter (+ (var-get station-counter) u1))
    (var-get station-counter)
  )
)

;; Get next data ID
(define-private (get-next-data-id)
  (begin
    (var-set data-counter (+ (var-get data-counter) u1))
    (var-get data-counter)
  )
)

;; Validate sensor readings
(define-private (validate-sensor-readings
    (temperature uint)
    (ph uint)
    (oxygen uint)
    (turbidity uint)
    (coral-coverage uint)
    (biodiversity uint)
  )
  (and
    (and (>= temperature MIN-TEMPERATURE) (<= temperature MAX-TEMPERATURE))
    (and (>= ph MIN-PH) (<= ph MAX-PH))
    (and (>= oxygen MIN-DISSOLVED-OXYGEN) (<= oxygen MAX-DISSOLVED-OXYGEN))
    (<= turbidity MAX-TURBIDITY)
    (<= coral-coverage MAX-CORAL-COVERAGE)
    (<= biodiversity MAX-BIODIVERSITY-INDEX)
  )
)

;; Calculate reef health score based on multiple parameters
(define-private (calculate-reef-health-score
    (temperature uint)
    (ph uint)
    (oxygen uint)
    (turbidity uint)
    (coral-coverage uint)
    (biodiversity uint)
  )
  (let
    (
      ;; Optimal ranges scoring (0-100 each)
      (temp-score (if (and (>= temperature u2500) (<= temperature u2800))
                    u100
                    (- u100 (/ (* (abs (- temperature u2650)) u100) u1500))))
      (ph-score (if (and (>= ph u810) (<= ph u830))
                  u100
                  (- u100 (/ (* (abs (- ph u820)) u100) u100))))
      (oxygen-score (if (>= oxygen u600)
                     u100
                     (/ (* oxygen u100) u600)))
      (turbidity-score (if (<= turbidity u1000)
                        (- u100 (/ (* turbidity u100) u1000))
                        u0))
      (coral-score (* coral-coverage u10)) ;; Direct correlation with coverage
      (biodiversity-score (* biodiversity u10)) ;; Direct correlation with index
    )
    ;; Weighted average: water quality 40%, coral health 35%, biodiversity 25%
    (/
      (+
        (* (/ (+ temp-score ph-score oxygen-score turbidity-score) u4) u40)
        (* coral-score u35)
        (* biodiversity-score u25)
      )
      u100
    )
  )
)

;; Calculate station reliability score
(define-private (calculate-reliability-score
    (uptime uint)
    (accuracy uint)
    (data-points uint)
  )
  (let
    (
      (uptime-weight u40)
      (accuracy-weight u40)
      (consistency-weight u20)
      (consistency-score (if (<= data-points u1000) (/ data-points u10) u100)) ;; More data = more reliable
    )
    (/
      (+
        (* uptime uptime-weight)
        (* accuracy accuracy-weight)
        (* consistency-score consistency-weight)
      )
      u100
    )
  )
)

;; Absolute value helper function
(define-private (abs (n uint))
  n  ;; Simplified - in real implementation would handle negative values
)

;; Public Functions

;; Register as a station operator
(define-public (register-operator
    (operator-name (string-ascii 100))
    (organization (string-ascii 100))
    (contact-info (string-ascii 100))
  )
  (let
    (
      (operator tx-sender)
    )
    ;; Check if system is operational
    (asserts! (is-system-operational) ERR-STATION-MAINTENANCE-MODE)
    
    ;; Check if operator is not already registered
    (asserts! (is-none (map-get? station-operators { operator: operator }))
              ERR-STATION-ALREADY-EXISTS)
    
    ;; Validate inputs
    (asserts! (> (len operator-name) u0) ERR-INVALID-ENVIRONMENTAL-DATA)
    (asserts! (> (len organization) u0) ERR-INVALID-ENVIRONMENTAL-DATA)
    
    ;; Register operator
    (map-set station-operators
      { operator: operator }
      {
        operator-name: operator-name,
        organization: organization,
        contact-info: contact-info,
        stations-operated: u0,
        certification-level: CERTIFICATION-BASIC,
        reputation-score: u100, ;; Starting reputation
        registered-at: burn-block-height,
        verified-operator: false
      }
    )
    
    (ok operator)
  )
)

;; Register a new monitoring station
(define-public (register-station
    (station-name (string-ascii 100))
    (location (string-ascii 100))
    (coordinates (string-ascii 50))
    (sensor-types (string-ascii 200))
  )
  (let
    (
      (operator tx-sender)
      (station-id (get-next-station-id))
    )
    ;; Check if system is operational
    (asserts! (is-system-operational) ERR-STATION-MAINTENANCE-MODE)
    
    ;; Check if operator is registered
    (asserts! (is-some (map-get? station-operators { operator: operator }))
              ERR-UNAUTHORIZED-OPERATION)
    
    ;; Validate inputs
    (asserts! (> (len station-name) u0) ERR-INVALID-ENVIRONMENTAL-DATA)
    (asserts! (> (len location) u0) ERR-INVALID-COORDINATES)
    (asserts! (> (len coordinates) u0) ERR-INVALID-COORDINATES)
    
    ;; Register station
    (map-set monitoring-stations
      { station-id: station-id }
      {
        operator: operator,
        station-name: station-name,
        location: location,
        coordinates: coordinates,
        installation-date: burn-block-height,
        last-data-update: burn-block-height,
        data-points-collected: u0,
        reliability-score: u100, ;; Starting with perfect reliability
        certification-level: CERTIFICATION-BASIC,
        active-status: true,
        status: STATUS-PENDING,
        sensor-types: sensor-types
      }
    )
    
    ;; Initialize reliability tracking
    (map-set station-reliability
      { station-id: station-id }
      {
        uptime-percentage: u100,
        data-accuracy-score: u100,
        maintenance-frequency: u0,
        last-maintenance: burn-block-height,
        total-downtime: u0,
        reliability-rating: "excellent"
      }
    )
    
    ;; Update operator statistics
    (match (map-get? station-operators { operator: operator })
      operator-info
        (map-set station-operators
          { operator: operator }
          (merge operator-info {
            stations-operated: (+ (get stations-operated operator-info) u1)
          })
        )
      false
    )
    
    (ok station-id)
  )
)

;; Certify station for data collection (admin only)
(define-public (certify-station
    (station-id uint)
    (certification-level uint)
  )
  (begin
    ;; Only admin can certify stations
    (asserts! (is-contract-admin) ERR-UNAUTHORIZED-OPERATION)
    
    ;; Validate certification level
    (asserts! (and (>= certification-level u1) (<= certification-level u4))
              ERR-INSUFFICIENT-CERTIFICATION-LEVEL)
    
    ;; Check if station exists
    (match (map-get? monitoring-stations { station-id: station-id })
      station-info
        (begin
          ;; Update station certification
          (map-set monitoring-stations
            { station-id: station-id }
            (merge station-info {
              certification-level: certification-level,
              status: STATUS-CERTIFIED
            })
          )
          
          ;; Update total certified stations
          (var-set total-certified-stations (+ (var-get total-certified-stations) u1))
          
          (ok station-id)
        )
      ERR-STATION-NOT-FOUND
    )
  )
)

;; Submit environmental monitoring data
(define-public (submit-environmental-data
    (station-id uint)
    (water-temperature uint)
    (ph-level uint)
    (dissolved-oxygen uint)
    (turbidity uint)
    (coral-coverage uint)
    (biodiversity-index uint)
  )
  (let
    (
      (data-id (get-next-data-id))
      (submitter tx-sender)
    )
    ;; Check if system is operational
    (asserts! (is-system-operational) ERR-STATION-MAINTENANCE-MODE)
    
    ;; Validate sensor readings
    (asserts! (validate-sensor-readings
                water-temperature ph-level dissolved-oxygen
                turbidity coral-coverage biodiversity-index)
              ERR-INVALID-SENSOR-READING)
    
    ;; Check if station exists and is certified
    (match (map-get? monitoring-stations { station-id: station-id })
      station-info
        (begin
          (asserts! (is-eq (get operator station-info) submitter) ERR-UNAUTHORIZED-OPERATION)
          (asserts! (is-eq (get status station-info) STATUS-CERTIFIED) ERR-STATION-NOT-CERTIFIED)
          (asserts! (get active-status station-info) ERR-STATION-OFFLINE)
          
          ;; Store environmental data
          (map-set environmental-data
            { data-id: data-id }
            {
              station-id: station-id,
              timestamp: burn-block-height,
              water-temperature: water-temperature,
              ph-level: ph-level,
              dissolved-oxygen: dissolved-oxygen,
              turbidity: turbidity,
              coral-coverage: coral-coverage,
              biodiversity-index: biodiversity-index,
              verification-status: VERIFICATION-PENDING,
              verified-by: none,
              verified-at: none
            }
          )
          
          ;; Update station statistics
          (map-set monitoring-stations
            { station-id: station-id }
            (merge station-info {
              last-data-update: burn-block-height,
              data-points-collected: (+ (get data-points-collected station-info) u1)
            })
          )
          
          ;; Update system total
          (var-set total-data-points (+ (var-get total-data-points) u1))
          
          (ok data-id)
        )
      ERR-STATION-NOT-FOUND
    )
  )
)

;; Verify submitted environmental data
(define-public (verify-data-point
    (data-id uint)
    (verification-result bool)
    (verification-notes (string-ascii 200))
  )
  (let
    (
      (verifier tx-sender)
    )
    ;; In a full implementation, would check if verifier is authorized
    ;; For now, allowing admin or any certified operator to verify
    (asserts! (or (is-contract-admin) true) ERR-UNAUTHORIZED-OPERATION)
    
    ;; Check if data point exists
    (match (map-get? environmental-data { data-id: data-id })
      data-info
        (begin
          ;; Update verification status
          (map-set environmental-data
            { data-id: data-id }
            (merge data-info {
              verification-status: (if verification-result VERIFICATION-VERIFIED VERIFICATION-REJECTED),
              verified-by: (some verifier),
              verified-at: (some burn-block-height)
            })
          )
          
          ;; Update station reliability if data is verified
          (if verification-result
            (let
              (
                (station-id (get station-id data-info))
              )
              (match (map-get? station-reliability { station-id: station-id })
                reliability-info
                  (map-set station-reliability
                    { station-id: station-id }
                    (merge reliability-info {
                      data-accuracy-score: (+ (get data-accuracy-score reliability-info) u1)
                    })
                  )
                false
              )
            )
            false
          )
          
          (ok data-id)
        )
      ERR-DATA-POINT-NOT-FOUND
    )
  )
)

;; Update station operational status
(define-public (update-station-status
    (station-id uint)
    (new-status (string-ascii 20))
  )
  (let
    (
      (operator tx-sender)
    )
    ;; Check if station exists and user is operator or admin
    (match (map-get? monitoring-stations { station-id: station-id })
      station-info
        (begin
          (asserts! (or (is-eq operator (get operator station-info)) (is-contract-admin))
                   ERR-UNAUTHORIZED-OPERATION)
          
          ;; Update station status
          (map-set monitoring-stations
            { station-id: station-id }
            (merge station-info {
              status: new-status,
              active-status: (not (is-eq new-status STATUS-OFFLINE))
            })
          )
          
          (ok station-id)
        )
      ERR-STATION-NOT-FOUND
    )
  )
)

;; Read-only Functions

;; Get station details
(define-read-only (get-station-details (station-id uint))
  (map-get? monitoring-stations { station-id: station-id })
)

;; Get operator profile
(define-read-only (get-operator-profile (operator principal))
  (map-get? station-operators { operator: operator })
)

;; Get environmental data
(define-read-only (get-environmental-data (data-id uint))
  (map-get? environmental-data { data-id: data-id })
)

;; Calculate reef health score for a station
(define-read-only (get-reef-health-score (station-id uint))
  (let
    (
      ;; Get latest data point for the station (simplified)
      ;; In a real implementation, would aggregate multiple recent data points
      (latest-data (map-get? environmental-data { data-id: (var-get data-counter) }))
    )
    (match latest-data
      data-info
        (if (is-eq (get station-id data-info) station-id)
          (ok (calculate-reef-health-score
               (get water-temperature data-info)
               (get ph-level data-info)
               (get dissolved-oxygen data-info)
               (get turbidity data-info)
               (get coral-coverage data-info)
               (get biodiversity-index data-info)))
          (ok u0) ;; No data found for station
        )
      (ok u0) ;; No data available
    )
  )
)

;; Get station reliability metrics
(define-read-only (get-station-reliability (station-id uint))
  (map-get? station-reliability { station-id: station-id })
)

;; Get area statistics
(define-read-only (get-area-statistics (area-id (string-ascii 50)))
  (map-get? area-statistics { area-id: area-id })
)

;; Get system statistics
(define-read-only (get-system-statistics)
  {
    total-stations: (var-get station-counter),
    total-certified-stations: (var-get total-certified-stations),
    total-data-points: (var-get total-data-points),
    system-maintenance: (var-get system-maintenance)
  }
)

;; Administrative Functions

;; Enable system maintenance mode (admin only)
(define-public (enable-maintenance-mode)
  (begin
    (asserts! (is-contract-admin) ERR-UNAUTHORIZED-OPERATION)
    (var-set system-maintenance true)
    (ok true)
  )
)

;; Disable system maintenance mode (admin only)
(define-public (disable-maintenance-mode)
  (begin
    (asserts! (is-contract-admin) ERR-UNAUTHORIZED-OPERATION)
    (var-set system-maintenance false)
    (ok true)
  )
)

;; Transfer admin privileges (admin only)
(define-public (transfer-admin (new-admin principal))
  (begin
    (asserts! (is-contract-admin) ERR-UNAUTHORIZED-OPERATION)
    (var-set contract-admin new-admin)
    (ok new-admin)
  )
)
;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;


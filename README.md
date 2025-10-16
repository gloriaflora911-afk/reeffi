
A decentralized coral conservation platform built on Stacks blockchain using Clarity smart contracts. ReefFi tokenizes coral conservation efforts to create economic incentives for reef protection and restoration.

## Overview

ReefFi revolutionizes ocean conservation by creating a tokenized ecosystem where coral reef protection becomes financially rewarding. The platform enables individuals and organizations to stake conservation tokens, monitor reef health, and earn rewards for successful conservation efforts.

## Architecture

The ReefFi system consists of two main smart contracts:

### 1. Reef Conservation Tokens (`reef-conservation-tokens.clar`)
- **Primary Contract**: Manages conservation tokens, staking, and reward distribution
- **Core Features**:
  - Conservation token minting and management
  - Staking mechanisms for reef protection commitments
  - Reward distribution based on conservation impact
  - Token trading and liquidity provisions
  - Impact scoring and reputation systems
  - Conservation milestone tracking

### 2. Ocean Monitoring Station (`ocean-monitoring-station.clar`)
- **Secondary Contract**: Manages monitoring stations and data collection
- **Core Features**:
  - Monitoring station registration and management
  - Environmental data collection and validation
  - Reef health scoring and trend analysis
  - Data integrity verification systems
  - Station operator certification
  - Automated alert systems for reef threats

## Key Features

### 🌊 Tokenized Conservation
- Mint conservation tokens tied to specific reef areas
- Stake tokens to commit to long-term reef protection
- Earn rewards based on measurable conservation outcomes
- Trade conservation tokens in secondary markets

### 📊 Scientific Monitoring
- Deploy IoT monitoring stations for real-time reef data
- Track water quality, temperature, pH, and biodiversity
- AI-powered analysis of reef health trends
- Automated threat detection and early warning systems

### 💰 Economic Incentives
- Reward successful conservation efforts with tokens
- Create sustainable financing for reef protection
- Enable corporate sustainability offsetting
- Support local coastal communities through conservation income

### 🔬 Data Integrity
- Blockchain-verified environmental data
- Tamper-proof monitoring station records
- Peer-reviewed conservation impact assessments
- Transparent reward distribution mechanisms

## Data Structures

### Conservation Token
```clarity
{
  token-id: uint,
  reef-location: (string-ascii 100),
  conservation-area: uint,
  token-holder: principal,
  minted-at: uint,
  staking-period: uint,
  impact-score: uint,
  rewards-earned: uint,
  status: (string-ascii 20)
}
```

### Monitoring Station
```clarity
{
  station-id: uint,
  operator: principal,
  location: (string-ascii 100),
  coordinates: (string-ascii 50),
  installation-date: uint,
  last-data-update: uint,
  data-points-collected: uint,
  reliability-score: uint,
  certification-level: uint,
  active-status: bool
}
```

### Environmental Data Point
```clarity
{
  data-id: uint,
  station-id: uint,
  timestamp: uint,
  water-temperature: uint,
  ph-level: uint,
  dissolved-oxygen: uint,
  turbidity: uint,
  coral-coverage: uint,
  biodiversity-index: uint,
  verified: bool
}
```

## Reef Health Metrics

### Water Quality Parameters
| Parameter | Optimal Range | Impact Weight |
|-----------|---------------|---------------|
| Temperature | 25-28°C | High |
| pH Level | 8.1-8.3 | High |
| Dissolved Oxygen | >6 mg/L | Medium |
| Turbidity | <10 NTU | Medium |
| Salinity | 34-37 ppt | Low |

### Biodiversity Indicators
- **Coral Coverage**: Percentage of living coral
- **Species Diversity**: Number of species observed
- **Fish Abundance**: Fish population density
- **Invertebrate Health**: Sea urchin and mollusk populations
- **Algae Balance**: Beneficial vs. harmful algae ratios

## Smart Contract Functions

### Reef Conservation Tokens

#### Public Functions
- `mint-conservation-token`: Mint new conservation tokens for reef areas
- `stake-tokens`: Stake tokens for long-term conservation commitment
- `unstake-tokens`: Unstake tokens after commitment period
- `claim-rewards`: Claim earned rewards based on conservation impact
- `transfer-tokens`: Transfer conservation tokens between users
- `burn-tokens`: Permanently remove tokens (for offsets)

#### Read-Only Functions
- `get-token-details`: Get detailed information about conservation tokens
- `get-user-balance`: Get user's token balance and staking info
- `calculate-rewards`: Calculate pending rewards for staked tokens
- `get-reef-impact-score`: Get impact score for specific reef areas
- `get-staking-info`: Get comprehensive staking information

### Ocean Monitoring Station

#### Public Functions
- `register-station`: Register a new monitoring station
- `certify-station`: Certify station for data collection (admin only)
- `submit-environmental-data`: Submit environmental monitoring data
- `update-station-status`: Update station operational status
- `verify-data-point`: Verify submitted environmental data

#### Read-Only Functions
- `get-station-details`: Get monitoring station information
- `get-environmental-data`: Get environmental data for analysis
- `get-reef-health-score`: Calculate reef health based on data
- `get-station-reliability`: Get station reliability metrics
- `get-area-statistics`: Get aggregated statistics for reef areas

## Conservation Impact Scoring

### Impact Calculation Formula
```clarity
Impact Score = 
  (Coral Coverage × 0.3) + 
  (Water Quality × 0.25) + 
  (Biodiversity × 0.25) + 
  (Restoration Activities × 0.2)
```

### Scoring Components
- **Coral Coverage**: 0-100 points based on living coral percentage
- **Water Quality**: 0-100 points based on multiple parameters
- **Biodiversity**: 0-100 points based on species richness
- **Restoration**: 0-100 points based on active restoration efforts

## Token Economics

### Token Minting
- Conservation tokens represent specific reef areas
- Minting requires proof of conservation commitment
- Token supply tied to available reef conservation areas
- Inflation controlled by conservation success metrics

### Staking Mechanism
- Minimum staking period: 6 months
- Maximum staking period: 5 years
- Rewards increase with longer staking commitments
- Early unstaking penalties support conservation fund

### Reward Distribution
- 70% to token stakers based on impact scores
- 20% to monitoring station operators
- 10% to platform development and maintenance

## Error Codes

| Code | Description |
|------|-------------|
| u700 | Token not found |
| u701 | Insufficient balance |
| u702 | Invalid staking period |
| u703 | Station not certified |
| u704 | Invalid environmental data |
| u705 | Unauthorized operation |
| u706 | Minimum staking period not met |
| u707 | Data verification failed |
| u708 | Station offline |
| u709 | Invalid reef coordinates |
| u710 | Conservation commitment expired |

## Usage Examples

### Mint Conservation Token
```clarity
(mint-conservation-token 
  "Great Barrier Reef Section A"
  "27.2°S, 153.1°E"
  u1000000  ;; 1,000,000 square meters
  u31536000) ;; 1 year commitment
```

### Stake Conservation Tokens
```clarity
(stake-tokens 
  u1   ;; Token ID
  u500 ;; Stake 500 tokens
  u31536000) ;; 1 year staking period
```

### Register Monitoring Station
```clarity
(register-station
  "Coral Triangle Monitor 1"
  "Bunaken National Park"
  "1.6°N, 124.8°E"
  u3) ;; Certification level 3
```

### Submit Environmental Data
```clarity
(submit-environmental-data
  u1     ;; Station ID
  u2700  ;; Temperature: 27.0°C
  u820   ;; pH: 8.20
  u75    ;; Dissolved Oxygen: 7.5 mg/L
  u8     ;; Turbidity: 8 NTU
  u65    ;; Coral Coverage: 65%
  u78)   ;; Biodiversity Index: 78
```

## Development

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet)
- Node.js (for testing)

### Setup
1. Clone the repository
2. Navigate to project directory: `cd reeffi`
3. Check contracts: `clarinet check`
4. Run tests: `clarinet test`

### Testing
The project includes comprehensive tests for all contract functions:
- Token minting and staking workflows
- Environmental data submission and verification
- Reward calculation and distribution
- Station certification and management

## Scientific Partnerships

ReefFi collaborates with leading marine research institutions:
- **Australian Institute of Marine Science**: Coral health monitoring protocols
- **Woods Hole Oceanographic Institution**: Deep sea monitoring technology
- **Scripps Institution of Oceanography**: Climate change impact research
- **Hawaii Institute of Marine Biology**: Coral restoration techniques

## Conservation Impact

### Global Reef Protection Goals
- Monitor 10,000 square kilometers of reef by 2025
- Deploy 1,000 monitoring stations worldwide
- Support 500 local conservation initiatives
- Protect 50 critically endangered coral species

### Technology Integration
- **IoT Sensors**: Real-time water quality monitoring
- **Satellite Imagery**: Large-scale reef health assessment
- **AI/ML Models**: Predictive reef health analytics
- **Blockchain**: Immutable conservation records

## Sustainability Model

### Funding Sources
- Conservation token sales and trading fees
- Corporate sustainability partnerships
- Government conservation grants
- Research institution collaborations

### Revenue Allocation
- 60% to conservation activities and rewards
- 25% to monitoring infrastructure
- 10% to research and development
- 5% to platform operations

## Compliance & Certification

### Environmental Standards
- ISO 14001: Environmental Management Systems
- Marine Stewardship Council: Sustainable fishing practices
- Green Climate Fund: Climate adaptation projects
- UN Sustainable Development Goals: Ocean conservation targets

### Data Standards
- FAIR Principles: Findable, Accessible, Interoperable, Reusable
- Ocean Data Standards: International oceanographic data formats
- Blockchain Standards: Immutable environmental data recording

## Future Roadmap

- [ ] Mobile app for citizen science participation
- [ ] Integration with satellite reef monitoring
- [ ] Cross-chain interoperability for global reef networks
- [ ] AI-powered reef restoration recommendations
- [ ] Virtual reality reef exploration and education
- [ ] Carbon credit integration for blue carbon sequestration
- [ ] Insurance products for reef-dependent communities
- [ ] Gamification features for conservation engagement

## Community Engagement

### Stakeholder Groups
- **Marine Biologists**: Scientific expertise and validation
- **Local Communities**: Traditional knowledge and stewardship
- **Conservation Organizations**: Implementation and advocacy
- **Technology Developers**: Platform enhancement and integration
- **Investors**: Sustainable financing and impact measurement

### Participation Opportunities
- Token staking for passive reef protection
- Monitoring station operation for active involvement
- Data verification through citizen science
- Educational content creation and sharing
- Community governance participation

## Risk Management

### Environmental Risks
- Climate change acceleration beyond model predictions
- Natural disasters affecting monitoring infrastructure
- Coral bleaching events reducing conservation effectiveness

### Technical Risks
- Smart contract vulnerabilities and exploits
- Data manipulation or false reporting
- Monitoring station hardware failures

### Mitigation Strategies
- Diversified geographic reef portfolio
- Multi-layered data verification systems
- Insurance coverage for critical infrastructure
- Regular security audits and updates

## Contributing

1. Fork the repository
2. Create a feature branch
3. Implement changes with comprehensive tests
4. Submit pull request with impact documentation
5. Participate in community review process

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contact

For questions, partnerships, or support:
- GitHub Issues for technical questions
- Email: conservation@reeffi.org for partnerships
- Twitter: @ReefFi for updates and news
- Discord: ReefFi Community for discussions

---

**ReefFi** - Protecting Our Oceans Through Blockchain Innovation 🌊🐠🪸
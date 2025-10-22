
## Overview

The Farm Input Price Oracle is a decentralized smart contract system built on the Stacks blockchain that provides real-time price feeds for agricultural input markets. This oracle serves as a reliable price discovery mechanism for various farm inputs including seeds, fertilizers, pesticides, and equipment.

## Features

### Core Functionality
- **Multi-Asset Price Feeds**: Support for multiple farm input categories
- **Oracle Network**: Decentralized price submission from authorized oracles
- **Price Aggregation**: Automatic price averaging and validation
- **Historical Data**: Price history tracking and analytics
- **Access Control**: Role-based permissions for oracle operators
- **Price Validation**: Automatic outlier detection and filtering

### Supported Farm Input Categories
- Seeds (corn, wheat, soybeans, etc.)
- Fertilizers (nitrogen, phosphorus, potassium)
- Pesticides and herbicides
- Farm equipment and machinery
- Fuel and energy costs
- Feed and livestock supplies

## Architecture

The system consists of a single smart contract that manages:

1. **Oracle Registry**: Manages authorized price oracles
2. **Price Feeds**: Stores current and historical prices for each asset
3. **Aggregation Logic**: Combines multiple price submissions into reliable feeds
4. **Access Control**: Manages permissions for different user roles

## Smart Contract Functions

### Public Functions
- `register-oracle`: Register a new price oracle
- `submit-price`: Submit price data for an asset
- `get-latest-price`: Retrieve the most recent price for an asset
- `get-price-history`: Get historical price data
- `update-asset-config`: Configure asset parameters

### Read-Only Functions  
- `get-asset-price`: Get current price for a specific asset
- `get-oracle-info`: Get information about registered oracles
- `is-oracle-authorized`: Check if an address is an authorized oracle
- `get-price-statistics`: Get aggregated price statistics

## Data Types

### Price Feed Structure
```clarity
{
  asset-id: (string-ascii 32),
  price: uint,
  timestamp: uint,
  oracle: principal,
  confidence: uint
}
```

### Asset Configuration
```clarity
{
  name: (string-ascii 50),
  category: (string-ascii 20),
  unit: (string-ascii 10),
  min-oracles: uint,
  deviation-threshold: uint
}
```

## Usage

### For Farmers
- Query current input prices for budgeting and procurement decisions
- Access historical price trends for planning
- Compare prices across different regions and suppliers

### For Suppliers
- Monitor market prices for competitive pricing strategies
- Track demand patterns and price volatility
- Access reliable price benchmarks

### For DeFi Applications
- Use as collateral pricing for agricultural loans
- Create price-based derivatives and insurance products
- Enable automated trading based on price feeds

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for mainnet deployment

### Installation
```bash
git clone <repository-url>
cd FarmOracle
clarinet check
```

### Testing
```bash
clarinet test
```

### Deployment
```bash
clarinet deploy
```

## Configuration

The system supports configuration for:
- Minimum number of oracles per asset
- Price deviation thresholds
- Update frequency requirements
- Oracle reputation scoring

## Security Considerations

- Only authorized oracles can submit price data
- Price submissions are validated against historical trends
- Multi-oracle consensus prevents manipulation
- Time-weighted price feeds reduce volatility impact

## Roadmap

- [ ] Integration with external agricultural data APIs
- [ ] Mobile app for farmers and suppliers
- [ ] Advanced analytics dashboard
- [ ] Cross-chain price feed bridging
- [ ] Machine learning price prediction models

## Contributing

Please read CONTRIBUTING.md for details on our code of conduct and the process for submitting pull requests.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For technical support and questions:
- Create an issue on GitHub
- Join our community Discord
- Email: support@farmoracle.com
# Agro Supply Chain Traceability

A blockchain-based platform for tracking farm produce from planting to market, enhancing transparency and food safety through immutable record-keeping on the Stacks blockchain.

## Overview

This project leverages Clarity smart contracts to create a transparent, tamper-proof system for agricultural supply chain management. By recording each stage of a product's journey from farm to consumer, stakeholders can verify authenticity, ensure food safety compliance, and build trust across the supply chain.

## Key Features

- **End-to-End Traceability**: Track agricultural products from seed to shelf
- **Immutable Records**: Blockchain-backed data ensures transparency and prevents tampering
- **Multi-Stage Validation**: Verify each transition point in the supply chain
- **Enhanced Food Safety**: Quick identification of contamination sources and recall management
- **Stakeholder Trust**: Provide consumers with verifiable product origin and journey information

## Smart Contracts

### 1. Produce Registry
The `produce-registry` contract manages the registration and tracking of crop batches throughout their lifecycle.

**Core Functionality:**
- Register new crop batches with origin information
- Record farming processes and agricultural practices
- Track batch metadata including planting date, crop type, and location
- Update batch status as it progresses through the supply chain

### 2. Supply Chain Validator
The `supply-chain-validator` contract validates and records each stage of product movement from farm to consumer.

**Core Functionality:**
- Validate transitions between supply chain stages
- Record custody transfers between parties (farmer → distributor → retailer)
- Track timestamps and locations for each movement
- Ensure proper authorization for stage transitions

## Technology Stack

- **Blockchain**: Stacks (Bitcoin Layer 2)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Version Control**: Git/GitHub

## Project Structure

```
agro-supply-chain-traceability/
├── contracts/
│   ├── produce-registry.clar
│   └── supply-chain-validator.clar
├── tests/
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Getting Started

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet/getting-started) installed
- Node.js (v14 or higher)
- Git

### Installation

1. Clone the repository:
```bash
git clone https://github.com/aveevaricca/agro-supply-chain-traceability.git
cd agro-supply-chain-traceability
```

2. Install dependencies:
```bash
npm install
```

### Development

#### Check Contract Syntax
```bash
clarinet check
```

#### Run Tests
```bash
clarinet test
```

#### Start Local Console
```bash
clarinet console
```

## Use Cases

### For Farmers
- Register crop batches at planting
- Document farming practices and certifications
- Transfer custody when produce leaves the farm

### For Distributors
- Verify product authenticity upon receipt
- Record storage conditions and transport details
- Transfer custody to retailers

### For Retailers
- Confirm product journey from farm
- Display supply chain information to consumers
- Manage recalls efficiently if needed

### For Consumers
- Scan product codes to view complete supply chain history
- Verify organic/sustainable farming claims
- Make informed purchasing decisions

## Benefits

1. **Transparency**: Complete visibility into product journey
2. **Food Safety**: Rapid identification of contamination sources
3. **Fraud Prevention**: Blockchain verification prevents counterfeit products
4. **Compliance**: Automated record-keeping for regulatory requirements
5. **Market Access**: Small farmers can prove quality and origin
6. **Sustainability**: Verify sustainable and ethical farming practices

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is open source and available under the MIT License.

## Support

For questions, issues, or suggestions, please open an issue on GitHub.

## Roadmap

- [ ] IoT sensor integration for automated data collection
- [ ] Mobile app for easy QR code scanning
- [ ] Integration with certification bodies (USDA Organic, Fair Trade, etc.)
- [ ] Analytics dashboard for supply chain insights
- [ ] Multi-language support for global adoption

---

**Building trust through transparency in agriculture** 🌾⛓️

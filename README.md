# Personal Brand Smokescreen

**Makes you look like a thought leader while you're still thinking.**

## Overview

Personal Brand Smokescreen is a decentralized platform built on the Stacks blockchain using Clarity smart contracts. This system helps users craft compelling social media content by transforming ordinary ideas into viral-worthy threads and converting achievements into modest-sounding yet impressive statements.

## Features

### Hot Take Formatter
The Hot Take Formatter contract enables users to:
- Submit lukewarm ideas and transform them into viral thread starters
- Vote on the quality and virality of formatted hot takes
- Track engagement metrics for content performance
- Earn reputation points for creating high-performing takes

### Humblebrag Minifier
The Humblebrag Minifier contract provides:
- Achievement compression into modest-sounding sentences
- Authenticity scoring to maintain genuine humility
- Portfolio tracking of minified brags
- Community validation of humblebrag quality

## Smart Contracts

### `hot-take-formatter.clar`
Manages the lifecycle of hot takes from submission to viral status. Features include:
- Take submission and formatting
- Voting mechanism with weight-based scoring
- Virality threshold tracking
- Author reputation system

### `humblebrag-minifier.clar`
Handles achievement compression and humility scoring. Features include:
- Achievement submission with original and minified versions
- Authenticity scoring based on compression ratio
- Community validation system
- Personal portfolio management

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet test suite with Vitest

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (v16 or higher)
- Git

### Installation

```bash
git clone <repository-url>
cd Personal-Brand-Smokescreen
npm install
```

### Development

Check contract syntax:
```bash
clarinet check
```

Run tests:
```bash
clarinet test
```

### Project Structure

```
Personal-Brand-Smokescreen/
├── contracts/
│   ├── hot-take-formatter.clar
│   └── humblebrag-minifier.clar
├── tests/
│   ├── hot-take-formatter.test.ts
│   └── humblebrag-minifier.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Usage Examples

### Submitting a Hot Take
```clarity
(contract-call? .hot-take-formatter submit-take "Just a thought...")
```

### Voting on a Take
```clarity
(contract-call? .hot-take-formatter vote-on-take u1 true)
```

### Minifying an Achievement
```clarity
(contract-call? .humblebrag-minifier submit-achievement 
  "Led the entire engineering team to success" 
  "Helped out a bit")
```

## Contract Architecture

Both contracts are designed to operate independently without cross-contract calls or trait dependencies. They utilize:
- Native Clarity data types (uint, string-ascii, bool, principal)
- Maps for efficient data storage
- Read-only functions for data queries
- Public functions for state modifications
- Error handling with response types

## Security Considerations

- All functions include proper authorization checks
- Input validation on all public functions
- No external dependencies or trait implementations
- Gas-optimized operations

## Contributing

Contributions are welcome! Please ensure:
- All tests pass (`clarinet test`)
- Code follows Clarity best practices
- Documentation is updated

## License

MIT License - see LICENSE file for details

## Contact

For questions or support, please open an issue in the GitHub repository.

---

*Built with Clarity and Clarinet on the Stacks blockchain*

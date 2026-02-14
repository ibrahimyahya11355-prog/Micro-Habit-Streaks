# Micro-Habit-Streaks

**Tracks tiny daily actions with visual momentum**

## Overview

Micro-Habit-Streaks is a smart contract system built on the Stacks blockchain that helps users build sustainable habits through micro-actions and visual streak tracking. The system emphasizes consistency over perfection, making habit formation accessible and maintainable.

## Concept

The project is designed around the principle that small, consistent actions compound over time. Rather than demanding perfection, Micro-Habit-Streaks celebrates daily progress and provides supportive mechanisms to help users maintain momentum.

## Core Features

### Habit Tracking
- Create and manage multiple daily micro-habits
- Track completion status with timestamps
- Maintain visual streak counters
- Record historical habit data

### Friction Reducer
The friction-reducer contract pre-fills common habits at optimal times, reducing decision fatigue and making habit completion effortless. Features include:
- Automated habit suggestions based on user patterns
- Time-optimized habit scheduling
- Quick-action habit logging
- Default habit templates

### Comeback Mode
The comeback-mode contract provides a gentle restart flow after missed days, eliminating shame and encouraging users to continue their journey. Features include:
- Grace period for missed habits
- Gradual re-engagement mechanisms
- Streak preservation options
- Motivational restart flows

## Smart Contracts

### 1. friction-reducer.clar
Pre-fills common habits at optimal times to minimize barriers to completion.

**Key Functions:**
- Habit template management
- Optimal timing suggestions
- Quick-log functionality
- Pattern-based recommendations

### 2. comeback-mode.clar
Gentle restart flow that helps users re-engage after breaking their streak.

**Key Functions:**
- Grace period management
- Streak recovery options
- Re-engagement workflows
- Progress preservation

## Technology Stack

- **Blockchain:** Stacks
- **Smart Contract Language:** Clarity
- **Development Framework:** Clarinet
- **Version Control:** Git

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/ibrahimyahya11355-prog/Micro-Habit-Streaks.git

# Navigate to project directory
cd Micro-Habit-Streaks

# Install dependencies
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Start local development environment
clarinet console
```

## Project Structure

```
Micro-Habit-Streaks/
├── contracts/
│   ├── friction-reducer.clar
│   └── comeback-mode.clar
├── tests/
│   ├── friction-reducer.test.ts
│   └── comeback-mode.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Usage

### Creating a Habit

Users can create micro-habits by interacting with the friction-reducer contract. The system automatically suggests optimal times and reduces friction for habit completion.

### Maintaining Streaks

Daily habit completion is tracked automatically. Visual streak counters provide immediate feedback and motivation.

### Recovering from Breaks

If a streak is broken, the comeback-mode contract activates, providing a gentle path back to consistency without punishing past misses.

## Design Philosophy

1. **Micro over Macro:** Small, achievable actions beat ambitious goals
2. **Consistency over Perfection:** Regular practice matters more than flawless execution
3. **Compassion over Criticism:** Support users when they stumble
4. **Friction Reduction:** Make the right action the easiest action
5. **Visual Momentum:** Show progress in compelling, motivating ways

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License

## Author

Built with ❤️ by ibrahimyahya11355-prog

## Acknowledgments

- Stacks Foundation for blockchain infrastructure
- Clarinet team for development tools
- Behavioral psychology research on habit formation

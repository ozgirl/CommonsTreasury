# CommonsTreasury

A democratic funding protocol on Stacks that enables collective resource allocation through quadratic matching, empowering communities to govern shared treasuries transparently.

## Overview

CommonsTreasury implements a quadratic funding mechanism where individual stakes on proposals are matched by a shared treasury. The protocol ensures that proposals with broader stakeholder support receive proportionally larger matching allocations, promoting democratic governance over plutocratic control.

## Key Features

- **Quadratic Matching**: Proposals receive bonus funding based on the square root of stakeholder participation
- **Time-bound Windows**: Allocation windows operate within defined block ranges for clear governance cycles
- **Matching Treasury**: Community members contribute to a shared treasury that matches individual stakes
- **Direct Claims**: Proposers claim their allocations directly after window completion
- **Transparent Governance**: All stakes and proposals are recorded immutably on-chain

## How It Works

### For Window Coordinators

1. **Open Window**: Launch a new allocation window with a title, description, and duration
2. **Build Treasury**: Accept contributions to the matching treasury from sponsors
3. **Accept Proposals**: Community members submit proposals during the open period
4. **Close Window**: Finalize the window after the closing block and enable claims

### For Proposers

1. **Add Proposal**: Submit your proposal with a title and description
2. **Gather Stakes**: Community stakeholders stake STX on your proposal
3. **Claim Allocation**: After window completion, claim your stakes plus matching funds

### For Stakeholders

1. **Review Proposals**: Explore proposals seeking support in active windows
2. **Stake Resources**: Commit STX to proposals you support
3. **Amplify Impact**: Your stake is matched quadratically from the shared treasury

## Contract Functions

### Public Functions

- `open-window` - Launch a new allocation window
- `contribute-treasury` - Add funds to the matching treasury
- `add-proposal` - Submit a proposal for consideration
- `stake-proposal` - Stake resources on a specific proposal
- `close-window` - Finalize the window and enable claims (coordinator only)
- `claim-allocation` - Collect allocated funds (proposer only)

### Read-Only Functions

- `get-allocation-window` - Retrieve window details
- `get-proposal` - Get proposal information
- `get-stake` - View individual stakes
- `calculate-matching-allocation` - Calculate quadratic matching for a proposal

## Quadratic Funding Formula

The matching allocation for each proposal is calculated as:

```
matching_allocation = sqrt(stakeholder_count) × base_amount
```

This ensures that proposals with more unique stakeholders (regardless of stake size) receive larger matches, preventing wealthy individuals from dominating allocation decisions.

## Security Features

- Block-based time locks prevent premature actions
- Duplicate stake prevention per stakeholder per proposal
- Authorization checks for coordinators and proposers
- Transparent on-chain record keeping
- Maximum treasury commission cap (10%)
- Immutable window parameters post-creation

## Use Cases

- Community treasury governance
- Public goods funding
- Infrastructure development allocation
- Open source project support
- Social impact initiative funding
- Ecosystem development programs
- Resource commons management
- Participatory budgeting

## Best Practices

### For Coordinators

- Set appropriate window durations based on community needs
- Secure matching treasury commitments before opening
- Communicate allocation criteria and goals clearly
- Close windows promptly after expiration
- Ensure fair and transparent proposal review

### For Proposers

- Write clear, detailed proposal descriptions
- Include specific deliverables and timelines
- Engage with stakeholders before and during window
- Provide regular updates on proposal progress
- Claim allocations promptly after window completion

### For Stakeholders

- Review multiple proposals before staking
- Support proposals aligned with community values
- Understand quadratic matching mechanics
- Participate in community discussions
- Consider broad impact over personal benefit

## Governance Philosophy

CommonsTreasury embodies principles of democratic resource allocation:

### Democratic Participation
- Every stakeholder's voice matters equally
- Broad consensus is rewarded over concentrated capital
- Quadratic matching prevents plutocratic dominance

### Transparent Process
- All actions recorded on-chain
- Clear time boundaries for decision periods
- Predictable matching calculations

### Community Empowerment
- Coordinators facilitate, communities decide
- Proposers directly receive allocations
- No intermediary gatekeepers

## Advanced Concepts

### Quadratic Matching Mechanics

The quadratic formula creates powerful incentive alignment:

- **Broad support valued**: 100 stakeholders → 10× match
- **Diverse participation rewarded**: 10,000 stakeholders → 100× match
- **Sybil resistant**: Additional fake accounts have diminishing returns

### Stake Distribution Patterns

Different staking patterns reveal community sentiment:

- **Wide, shallow support**: Many small stakes → strong consensus signal
- **Narrow, deep support**: Few large stakes → limited consensus
- **Balanced distribution**: Mix of stake sizes → healthy engagement

## Security Considerations

All security best practices implemented:

- Atomic state transitions
- Time-based access controls at block level
- Role-based permissions for sensitive operations
- No reentrancy vulnerabilities
- Integer overflow protection via Clarity guarantees
- Immutable parameters after window creation

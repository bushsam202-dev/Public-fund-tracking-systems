# 💰 Public Fund Tracking System

A comprehensive Clarity smart contract for transparent public fund management on the Stacks blockchain. This system enables complete transparency in fund allocation, expenditure tracking, and budget management for government agencies and public institutions.

## 🌟 Features

- **Fund Management** 📊: Create and manage public funds with complete transparency
- **Allocation Tracking** 🎯: Track fund allocations to different departments and purposes
- **Expenditure Recording** 📝: Record and verify all expenditures with receipt tracking
- **Manager Authorization** 👥: Multi-level access control for fund managers
- **Budget Categories** 📈: Organize spending by categories with tracking
- **Fund Controls** 🔒: Freeze/unfreeze funds for administrative control
- **Utilization Analytics** 📊: Real-time fund and allocation utilization metrics

## 📁 Project Structure

```
public-fund-tracking-systems/
├── contracts/
│   └── public-fund-tracker.clar    # Main smart contract
├── tests/
│   └── public-fund-tracker.test.ts # TypeScript tests
├── Clarinet.toml                   # Project configuration
└── README.md                       # This file
```

## 🛠️ Installation & Setup

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- [Node.js](https://nodejs.org/) (for testing)

### Quick Start
```bash
# Clone the repository
git clone <your-repo-url>
cd public-fund-tracking-systems

# Check contract syntax
clarinet check

# Run tests
npm install
npm test

# Start local development network
clarinet integrate
```

## 📖 Contract Functions

### Public Functions

#### Fund Management
- `create-public-fund` - Create new public funds with budgets and managers
- `freeze-fund` - Temporarily freeze a fund (owner only)
- `unfreeze-fund` - Reactivate a frozen fund (owner only)

#### Fund Allocation
- `allocate-funds` - Allocate funds to departments/purposes (managers/owner)
- `cancel-allocation` - Cancel unused allocations (managers/owner)

#### Expenditure Tracking
- `record-expenditure` - Record fund expenditures with receipts (managers/owner)

#### Administration
- `authorize-fund-manager` - Authorize fund managers (owner only)

### Read-Only Functions
- `get-public-fund` - Retrieve fund details and status
- `get-fund-allocation` - View allocation information
- `get-expenditure` - Check expenditure records
- `get-fund-manager` - View manager authorization status
- `get-budget-category` - Category spending totals
- `get-fund-count` - Total number of funds
- `get-total-public-funds` - Total funds in system
- `get-fund-utilization` - Fund usage percentages and remaining budget
- `get-allocation-utilization` - Allocation spending percentages

## 🎯 Usage Examples

### Creating a Public Fund
```clarity
(contract-call? .public-fund-tracker create-public-fund
  "Infrastructure Development"
  "Fund for road and bridge construction projects"
  u100000000   ;; 100 STX total budget
  'SP1234567890ABCDEF  ;; Fund manager
  "Public Infrastructure"  ;; Purpose
)
```

### Authorizing a Fund Manager
```clarity
(contract-call? .public-fund-tracker authorize-fund-manager
  'SP-MANAGER-ADDRESS
  "John Smith"
  "Public Works Department"
)
```

### Allocating Funds to Department
```clarity
(contract-call? .public-fund-tracker allocate-funds
  u1                    ;; Fund ID
  "Transportation Dept" ;; Department
  "Highway maintenance and repairs"  ;; Purpose
  u25000000            ;; 25 STX allocation
)
```

### Recording an Expenditure
```clarity
(contract-call? .public-fund-tracker record-expenditure
  u1                   ;; Allocation ID
  "Road resurfacing materials purchased from ABC Corp"  ;; Description
  u5000000            ;; 5 STX amount
  'SP-VENDOR-ADDRESS  ;; Recipient
  "Materials"         ;; Category
  (some "0x1a2b3c...")  ;; Receipt hash (optional)
)
```

### Freezing a Fund (Emergency)
```clarity
(contract-call? .public-fund-tracker freeze-fund
  u1  ;; Fund ID
)
```

## 📊 Fund Status Flow

```
ACTIVE (0) ⇄ FROZEN (1)
    ↓
CLOSED (2)
```

## 🎯 Allocation Status Flow

```
PENDING (0) → APPROVED (1) → SPENT (2)
                ↓
          CANCELLED (3)
```

## 🔒 Security Features

- **Role-based Access Control**: Owner and authorized fund manager permissions
- **Fund Freeze Controls**: Emergency freeze capability for investigations
- **Budget Validation**: Prevents over-allocation and overspending
- **Receipt Tracking**: Optional receipt hash storage for audit trails
- **Allocation Cancellation**: Return unused allocated funds
- **Multi-level Authorization**: Owner override capabilities

## 📈 Transparency Benefits

- **Complete Visibility**: All fund movements recorded on-chain
- **Real-time Tracking**: Live budget utilization monitoring
- **Immutable Records**: Tamper-proof expenditure history
- **Public Accessibility**: Anyone can verify fund usage
- **Audit Trail**: Complete transaction history with timestamps
- **Category Tracking**: Organized spending by budget categories

## 🏦 Government Use Cases

- **Municipal Budgets**: City and county fund management
- **Infrastructure Projects**: Road, bridge, and public works funding
- **Education Funding**: School district budget allocation and tracking
- **Healthcare Spending**: Public health program fund management
- **Emergency Funds**: Disaster relief and emergency response budgets
- **Development Programs**: Community development initiative tracking

## 🧪 Testing

Run the comprehensive test suite:

```bash
npm install
npm test
```

Tests cover:
- Fund creation and management
- Allocation workflows
- Expenditure recording and validation
- Manager authorization processes
- Fund freeze/unfreeze operations
- Utilization calculations
- Access control mechanisms

## 🚦 Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 401 | ERR_UNAUTHORIZED | Access denied |
| 402 | ERR_INVALID_FUND | Invalid fund parameters |
| 403 | ERR_INSUFFICIENT_BALANCE | Not enough funds available |
| 404 | ERR_ALLOCATION_NOT_FOUND | Allocation doesn't exist |
| 405 | ERR_EXPENDITURE_NOT_FOUND | Expenditure not found |
| 406 | ERR_INVALID_AMOUNT | Invalid amount specified |
| 407 | ERR_FUND_FROZEN | Fund is frozen |
| 408 | ERR_ALREADY_EXISTS | Resource already exists |

## 💡 Key Benefits

- **Enhanced Accountability** ✅: Complete transparency in public fund usage
- **Fraud Prevention** 🛡️: Immutable record-keeping prevents tampering
- **Efficient Oversight** 👁️: Real-time monitoring of budget utilization
- **Public Trust** 🤝: Citizens can verify how taxes are spent
- **Automated Controls** ⚙️: Built-in budget validation and controls
- **Audit Ready** 📋: Complete audit trail available instantly
- **Cost Effective** 💸: Reduces administrative overhead

## 🎯 Impact Areas

- **Government Transparency**: Open access to public spending data
- **Civic Engagement**: Citizens can monitor government expenditures
- **Budget Planning**: Historical data improves future budget decisions
- **Compliance**: Automated compliance with spending regulations
- **Accountability**: Officials accountable for fund allocation decisions
- **Efficiency**: Streamlined fund management processes

## 🌟 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add comprehensive tests
5. Run `clarinet check` to validate
6. Submit a pull request

## 📄 License

This project is licensed under the MIT License.

## 🤝 Support

For questions or support:
- Create an issue on GitHub
- Check the [Stacks documentation](https://docs.stacks.co/)
- Visit the [Clarinet documentation](https://docs.hiro.so/stacks/clarinet-js-sdk)

## 🚀 Deployment

Ready for deployment on:
- **Stacks Testnet**: For testing and development
- **Stacks Mainnet**: For production public fund tracking

---

Built with ❤️ for transparent governance and public accountability using Stacks blockchain technology.

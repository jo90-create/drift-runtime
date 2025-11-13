# Drift-Runtime Smart Contract

## Description

Drift-Runtime is an autonomous customs compliance blockchain smart contract built on Stacks/Clarity. It revolutionizes international trade through decentralized customs validation, predictive duty calculation, and dynamic trade route optimization. The contract implements a novel Proof-of-Compliance mechanism where validator nodes (customs authorities and certified trade partners) stake their credentials to validate shipments and earn rewards.

The contract creates a living ecosystem where customs processes are recorded on-chain with immutable audit trails. Each shipment generates a unique drift-token that accumulates compliance credits throughout the supply chain, reducing inspection risk and streamlining cross-border trade. The platform integrates IoT sensor data, automated letter-of-credit execution, and multi-jurisdictional compliance tracking.

## Features

- **Validator Staking System**: Customs authorities and trade partners can register as validators by staking STX tokens, building reputation through successful validations
- **Shipment Tracking**: Comprehensive shipment management with compliance scoring, duty calculation, and status tracking from origin to destination
- **Drift Tokens**: Unique tokens for each shipment that accumulate compliance credits, reducing inspection likelihood and proving regulatory adherence
- **Trade Route Optimization**: Dynamic trade route management with optimization scores and duty rate tracking across jurisdictions
- **Letter of Credit Automation**: Smart contract-based letter of credit issuance and automatic release upon customs clearance
- **Compliance Audit Trail**: Immutable record of all compliance checkpoints, validator actions, and jurisdictional notes for regulatory transparency
- **IoT Sensor Integration**: On-chain recording of real-time cargo condition data including temperature, humidity, location, and condition status
- **Predictive Inspection Scoring**: AI-simulated inspection likelihood calculation based on compliance history and risk factors
- **Reputation System**: Validator reputation scoring based on validation accuracy and participation
- **Multi-Jurisdiction Support**: Cross-border compliance tracking with jurisdiction-specific audit entries

## Contract Functions

### Read-Only Functions

**`(get-validator (validator principal))`**
- Returns validator information including stake amount, credentials, reputation score, and validation history
- Parameters: validator principal address
- Returns: Optional validator record with all registration details

**`(get-shipment (shipment-id uint))`**
- Retrieves complete shipment details including origin, destination, compliance status, and validator assignment
- Parameters: shipment-id (unique identifier)
- Returns: Optional shipment record with tracking and compliance data

**`(get-drift-token (token-id uint))`**
- Fetches drift token information including accumulated compliance credits and risk level
- Parameters: token-id (corresponds to shipment-id)
- Returns: Optional drift token record

**`(get-trade-route (route-id uint))`**
- Returns trade route details including countries, duty rates, and optimization scores
- Parameters: route-id (unique identifier)
- Returns: Optional trade route record

**`(get-letter-of-credit (shipment-id uint))`**
- Retrieves letter of credit status, amount, and release information
- Parameters: shipment-id
- Returns: Optional letter of credit record

**`(get-audit-entry (shipment-id uint) (checkpoint uint))`**
- Gets specific audit trail entry for a shipment at a given checkpoint
- Parameters: shipment-id, checkpoint number
- Returns: Optional audit record with validator, timestamp, and jurisdiction

**`(get-sensor-data (shipment-id uint) (sensor-id uint))`**
- Retrieves IoT sensor readings for a specific shipment sensor
- Parameters: shipment-id, sensor-id
- Returns: Optional sensor data record

**`(predict-inspection-likelihood (shipment-id uint))`**
- Calculates predicted inspection likelihood based on compliance credits and risk scoring
- Parameters: shipment-id
- Returns: Response with inspection risk score (lower is better)

### Public Functions

**`(register-validator (credentials (string-ascii 100)))`**
- Registers caller as a customs validator by staking minimum required STX
- Parameters: credentials string (regulatory certification details)
- Returns: Response with validator-id on success
- Transfers min-validator-stake (1,000,000 microSTX) from caller to contract

**`(increase-validator-stake (amount uint))`**
- Allows existing validators to increase their stake for higher reputation
- Parameters: amount in microSTX to add to stake
- Returns: Response with new total stake amount

**`(create-shipment (origin destination cargo-description declared-value predicted-duty))`**
- Creates new shipment record with automatic drift token generation and risk scoring
- Parameters: origin (string), destination (string), cargo description, value, predicted duty
- Returns: Response with new shipment-id
- Automatically assigns inspection score and initializes compliance tracking

**`(validate-shipment (shipment-id uint) (compliance-passed bool))`**
- Validator function to validate shipment compliance and update status
- Parameters: shipment-id, compliance-passed boolean
- Returns: Response with success/failure
- Awards compliance credits, updates drift token, increases validator reputation
- Only callable by registered active validators

**`(add-audit-entry (shipment-id checkpoint action jurisdiction notes))`**
- Records compliance checkpoint in immutable audit trail
- Parameters: shipment-id, checkpoint number, action string, jurisdiction, notes
- Returns: Response with success/failure
- Only callable by active validators

**`(record-sensor-data (shipment-id sensor-id temperature humidity location condition-status))`**
- Records IoT sensor data for shipment cargo monitoring
- Parameters: shipment-id, sensor-id, temperature (int), humidity, location, condition status
- Returns: Response with success/failure
- Only callable by shipment owner (shipper)

**`(create-trade-route (route-name origin-country destination-country average-duty-rate))`**
- Creates new optimized trade route with duty rate information
- Parameters: route name, origin country, destination country, average duty rate
- Returns: Response with new route-id
- Only callable by contract owner

**`(update-route-optimization (route-id uint) (new-score uint))`**
- Updates trade route optimization score based on performance metrics
- Parameters: route-id, new optimization score
- Returns: Response with success/failure
- Only callable by contract owner

**`(issue-letter-of-credit (shipment-id beneficiary amount))`**
- Issues letter of credit tied to shipment for automated trade finance
- Parameters: shipment-id, beneficiary principal, amount in microSTX
- Returns: Response with success/failure
- Only callable by shipment owner

**`(release-letter-of-credit (shipment-id uint))`**
- Releases letter of credit funds to beneficiary upon customs clearance
- Parameters: shipment-id
- Returns: Response with success/failure
- Only callable by validators after shipment validation
- Automatically transfers funds from issuer to beneficiary

**`(update-shipment-status (shipment-id uint) (new-status (string-ascii 20)))`**
- Updates shipment status throughout supply chain
- Parameters: shipment-id, new status string
- Returns: Response with success/failure
- Callable by shipper or any validator

**`(award-compliance-credits (shipment-id uint) (credits uint))`**
- Awards additional compliance credits to shipment and drift token
- Parameters: shipment-id, credits amount
- Returns: Response with success/failure
- Only callable by active validators

**`(deactivate-validator (validator-principal principal))`**
- Deactivates validator preventing further validations
- Parameters: validator principal address
- Returns: Response with success/failure
- Only callable by contract owner

## Usage Examples

### Example 1: Register as a Validator
```clarity
(contract-call? .drift-runtime register-validator "Customs Authority License #12345-US-CBP")
```
This registers the caller as a validator by staking 1,000,000 microSTX and providing customs authority credentials.

### Example 2: Create International Shipment
```clarity
(contract-call? .drift-runtime create-shipment
  "Shanghai-CN"
  "Los Angeles-US"
  "Electronic components: 500 units semiconductor chips"
  u50000000
  u5000000)
```
Creates a shipment from China to USA with declared value of 50 STX and predicted duty of 5 STX.

### Example 3: Validate Shipment Compliance
```clarity
(contract-call? .drift-runtime validate-shipment u1 true)
```
A registered validator validates shipment #1, awarding compliance credits and updating risk scores.

### Example 4: Record IoT Sensor Data
```clarity
(contract-call? .drift-runtime record-sensor-data
  u1
  u1
  22
  u45
  "Pacific Ocean - 35.2N 140.5E"
  "normal")
```
Records temperature (22°C), humidity (45%), and location for shipment #1 sensor #1.

### Example 5: Add Compliance Audit Entry
```clarity
(contract-call? .drift-runtime add-audit-entry
  u1
  u1
  "Pre-clearance inspection completed"
  "US-CBP"
  "All documentation verified, cargo inspection waived due to high compliance score")
```
Adds audit trail entry at checkpoint 1 for US Customs and Border Protection.

### Example 6: Issue Letter of Credit
```clarity
(contract-call? .drift-runtime issue-letter-of-credit
  u1
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  u50000000)
```
Shipper issues 50 STX letter of credit to beneficiary, tied to shipment clearance.

### Example 7: Release Letter of Credit
```clarity
(contract-call? .drift-runtime release-letter-of-credit u1)
```
Validator releases letter of credit after successful customs clearance, automatically transferring funds.

### Example 8: Check Inspection Likelihood
```clarity
(contract-call? .drift-runtime predict-inspection-likelihood u1)
```
Returns predicted inspection risk score for shipment #1 based on compliance history.

### Example 9: Create Trade Route
```clarity
(contract-call? .drift-runtime create-trade-route
  "Asia-Pacific Express"
  "China"
  "United States"
  u10)
```
Creates optimized trade route with 10% average duty rate (contract owner only).

### Example 10: Award Compliance Credits
```clarity
(contract-call? .drift-runtime award-compliance-credits u1 u25)
```
Validator awards 25 additional compliance credits to shipment #1 for exceptional documentation.

## Testing

### Prerequisites
- Clarinet CLI installed
- Node.js and npm (for TypeScript tests)

### Running Clarinet Check
```bash
cd drift-runtime
clarinet check
```
Validates contract syntax and performs static analysis.

### Running Unit Tests
```bash
npm install
npm test
```
Executes all test suites in the `./tests` folder using Clarinet's TypeScript SDK.

### Test Coverage Areas
- Validator registration and staking mechanics
- Shipment creation and lifecycle management
- Drift token accumulation and credit system
- Compliance validation by multiple validators
- Letter of credit issuance and release flows
- Audit trail immutability and multi-jurisdiction tracking
- IoT sensor data recording and retrieval
- Trade route optimization scoring
- Inspection likelihood prediction accuracy
- Authorization and access control for all functions
- Error handling for invalid states and unauthorized access

### Manual Testing with Clarinet Console
```bash
clarinet console
```
Opens interactive REPL for manual contract interaction and state inspection.

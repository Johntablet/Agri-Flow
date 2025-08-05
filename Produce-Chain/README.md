# AgriTrace: Comprehensive Agricultural Supply Chain Management Platform

A blockchain-based solution for agricultural product traceability that enables transparent tracking from farm to consumer. This smart contract facilitates secure stakeholder management, real-time product lifecycle monitoring, quality assurance protocols, ownership transfers, geographic tracking, and immutable audit trails.

## Key Features

- **Multi-role stakeholder authentication** and reputation management
- **End-to-end product lifecycle tracking** with status transitions
- **Quality assessment and certification** compliance monitoring
- **Real-time geographic location updates** and movement tracking
- **Secure ownership transfers** with complete audit trails
- **Market valuation tracking** and pricing transparency
- **Comprehensive transaction history** and compliance reporting

## System Overview

### Constants and Configuration

- **Default Quality Threshold**: 60 (out of 100)
- **Reputation Score Range**: 0-100
- **Contract Owner**: Deployment address with administrative privileges

### Core Components

1. **Stakeholder Management**: Role-based access control with reputation scoring
2. **Product Registry**: Comprehensive agricultural product catalog
3. **Event Tracking**: Immutable supply chain event logging
4. **Quality Assurance**: Inspector-based quality assessments
5. **Geographic Tracking**: Location history and movement monitoring
6. **Market Valuation**: Dynamic pricing and market value tracking

## Data Structures

### Stakeholders
```clarity
{
    role-type: (string-ascii 30),
    is-active: bool,
    reputation-level: uint,
    registration-block: uint,
    last-activity-block: uint
}
```

### Agricultural Products
```clarity
{
    product-description: (string-ascii 50),
    original-producer: principal,
    current-owner: principal,
    lifecycle-status: (string-ascii 30),
    quality-rating: uint,
    creation-block: uint,
    geographic-location: (string-ascii 100),
    market-price: uint,
    certified-quality: bool,
    category-type: (string-ascii 30),
    last-updated-block: uint
}
```

### Supply Chain Events
```clarity
{
    initiator-address: principal,
    recipient-address: principal,
    event-type: (string-ascii 30),
    timestamp-block: uint,
    event-description: (string-ascii 200),
    verification-confirmed: bool,
    transaction-value: uint
}
```

## Functions Reference

### Administrative Functions

#### `register-supply-chain-participant`
**Purpose**: Register a new stakeholder in the system  
**Access**: Contract owner only  
**Parameters**:
- `participant-address`: Principal address of the stakeholder
- `participant-role`: Role type (e.g., "farmer", "distributor", "retailer")
- `initial-reputation`: Starting reputation score (0-100)

#### `update-stakeholder-status`
**Purpose**: Activate or deactivate a stakeholder  
**Access**: Contract owner only  
**Parameters**:
- `participant-address`: Stakeholder's principal address
- `new-active-status`: Boolean active status

#### `adjust-quality-threshold`
**Purpose**: Modify the system-wide quality threshold  
**Access**: Contract owner only  
**Parameters**:
- `new-threshold`: New quality threshold (0-100)

#### `update-stakeholder-reputation`
**Purpose**: Update a stakeholder's reputation score  
**Access**: Contract owner only  
**Parameters**:
- `participant-address`: Stakeholder's principal address
- `new-reputation-score`: New reputation value (0-100)

### Product Management Functions

#### `create-agricultural-product`
**Purpose**: Register a new agricultural product  
**Access**: Active stakeholders  
**Parameters**:
- `product-unique-id`: Unique identifier for the product
- `product-description`: Description of the product (max 50 chars)
- `initial-coordinates`: Geographic coordinates (max 100 chars)
- `initial-market-value`: Starting market price
- `product-category`: Product category (max 30 chars)

#### `update-product-lifecycle-status`
**Purpose**: Update the current status of a product  
**Access**: Product owner  
**Parameters**:
- `product-unique-id`: Product identifier
- `new-status`: New lifecycle status
- `status-update-notes`: Description of status change

#### `transfer-product-ownership`
**Purpose**: Transfer ownership of a product  
**Access**: Current product owner  
**Parameters**:
- `product-unique-id`: Product identifier
- `new-owner-address`: New owner's principal address
- `transfer-documentation`: Transfer details and notes
- `transfer-value`: Transaction value

### Quality Assurance Functions

#### `perform-quality-inspection`
**Purpose**: Conduct quality assessment of a product  
**Access**: High-reputation stakeholders (≥80 reputation)  
**Parameters**:
- `product-unique-id`: Product identifier
- `quality-score`: Assessment score (0-100)
- `inspection-notes`: Detailed inspection notes
- `certification-type`: Type of certification

### Geographic Tracking Functions

#### `update-product-location`
**Purpose**: Update the geographic location of a product  
**Access**: Product owner  
**Parameters**:
- `product-unique-id`: Product identifier
- `new-coordinates`: New geographic coordinates
- `movement-description`: Description of the movement
- `transport-method`: Method of transportation

### Market Functions

#### `update-market-valuation`
**Purpose**: Update the market price of a product  
**Access**: Stakeholders with ≥70 reputation  
**Parameters**:
- `product-unique-id`: Product identifier
- `new-market-price`: New market price
- `valuation-justification`: Reason for price change

### Read-Only Query Functions

- `get-product-details`: Retrieve complete product information
- `get-stakeholder-info`: Get stakeholder details and status
- `get-supply-chain-event`: Query specific supply chain events
- `get-quality-assessment-record`: Access quality inspection records
- `get-location-update-record`: Retrieve location history
- `get-current-quality-threshold`: Get system quality threshold
- `get-total-events-count`: Get total number of events
- `get-system-initialization-info`: Get contract deployment info

## Usage Examples

### 1. Register a New Farmer
```clarity
(contract-call? .agritrace register-supply-chain-participant
    'SP1FARMER123... 
    "farmer" 
    u75)
```

### 2. Create a New Product
```clarity
(contract-call? .agritrace create-agricultural-product
    u1001
    "Organic Tomatoes - Batch #2024-001"
    "40.7128,-74.0060"
    u500
    "vegetables")
```

### 3. Perform Quality Inspection
```clarity
(contract-call? .agritrace perform-quality-inspection
    u1001
    u85
    "Excellent quality organic tomatoes. No pesticide residue detected."
    "organic-certified")
```

### 4. Transfer Ownership
```clarity
(contract-call? .agritrace transfer-product-ownership
    u1001
    'SP1DISTRIBUTOR456...
    "Sale to regional distributor. Payment confirmed."
    u750)
```

### 5. Update Location
```clarity
(contract-call? .agritrace update-product-location
    u1001
    "40.7589,-73.9851"
    "Product transported to distribution center in NYC"
    "refrigerated-truck")
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u1 | ERR-UNAUTHORIZED-ACCESS | User lacks required permissions |
| u2 | ERR-PRODUCT-NOT-FOUND | Product ID doesn't exist |
| u3 | ERR-INVALID-STATUS-TRANSITION | Invalid status change |
| u4 | ERR-RECORD-ALREADY-EXISTS | Attempting to create duplicate record |
| u5 | ERR-INVALID-INPUT-DATA | Input validation failed |
| u6 | ERR-STAKEHOLDER-INACTIVE | Stakeholder account is inactive |
| u7 | ERR-INSUFFICIENT-REPUTATION | Insufficient reputation for operation |

## Deployment

### Prerequisites
- Stacks blockchain environment
- Clarity smart contract deployment tools
- Sufficient STX tokens for deployment

### Deployment Steps
1. Compile the contract using Clarinet or similar tools
2. Deploy to testnet for testing
3. Verify all functions work as expected
4. Deploy to mainnet with proper initialization

### Post-Deployment Setup
1. Register initial stakeholders using `register-supply-chain-participant`
2. Set appropriate quality thresholds with `adjust-quality-threshold`
3. Verify read-only functions return expected data

## Security Considerations

- **Access Control**: Functions are protected by role-based permissions
- **Data Validation**: All inputs are validated before processing
- **Reputation System**: Prevents low-reputation users from critical operations
- **Immutable Records**: All events are permanently recorded on blockchain
- **Owner Privileges**: Critical system functions require contract owner access
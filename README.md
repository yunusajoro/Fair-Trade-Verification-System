# 🌿 Fair Trade Verification System

A blockchain-based system that certifies and verifies fair trade practices on the Stacks blockchain. Consumers can scan QR codes to view the complete journey of products with proof of fair wages and ethical labor practices.

## 🚀 Features

- **🏭 Producer Registration**: Register fair trade producers with location and certification data
- **📦 Product Tracking**: Track products with fair wage amounts and ethical scores  
- **✅ Certification System**: Issue and manage certifications from authorized certifiers
- **🔗 Supply Chain Tracking**: Record the complete journey from production to consumer
- **📱 QR Code Verification**: Verify product authenticity using QR code hashes
- **📊 Fair Trade Scoring**: Calculate comprehensive fair trade scores
- **🔒 Immutable Records**: All data stored on blockchain for transparency

## 📋 Contract Functions

### Public Functions

#### Producer Management
- `register-producer(name, location)` - Register a new fair trade producer
- `authorize-certifier(certifier)` - Authorize a principal to issue certifications (owner only)

#### Certification
- `issue-certification(producer-id, type, validity-period, audit-score)` - Issue certification to producer
- `certify-product(product-id)` - Certify a product meets fair trade standards

#### Product Management  
- `register-product(name, producer-id, category, fair-wage, labor-score, env-score, qr-hash)` - Register new product
- `add-supply-chain-entry(product-id, stage, location, notes)` - Add supply chain tracking entry

### Read-Only Functions

#### Information Retrieval
- `get-product-info(product-id)` - Get complete product information
- `get-producer-info(producer-id)` - Get producer details and certification level
- `get-certification-info(cert-id)` - Get certification details and validity
- `get-supply-chain-entry(tracking-id)` - Get supply chain entry details

#### Verification
- `verify-product-authenticity(product-id, qr-hash)` - Verify product using QR code
- `is-certification-valid(cert-id)` - Check if certification is still valid
- `get-fair-trade-score(product-id)` - Calculate overall fair trade score
- `is-authorized-certifier(certifier)` - Check if principal can issue certifications

#### Stats
- `get-contract-stats()` - Get contract statistics and totals

## 🔧 Usage Instructions

### 1. Deploy Contract
```bash
clarinet deploy
```

### 2. Authorize Certifiers
```clarity
;; Contract owner authorizes certifying organizations
(contract-call? .FairTrade authorize-certifier 'SP1CERTIFIER...)
```

### 3. Register Producer
```clarity
;; Register a fair trade coffee producer
(contract-call? .FairTrade register-producer "Guatemala Coffee Co" "Guatemala City")
```

### 4. Issue Certification
```clarity
;; Authorized certifier issues certification
(contract-call? .FairTrade issue-certification u1 "Fair Trade Organic" u52560 u85)
```

### 5. Register Product
```clarity
;; Register coffee product with fair trade data
(contract-call? .FairTrade register-product 
    "Organic Guatemalan Coffee" 
    u1 
    "Coffee" 
    u1500 
    u90 
    u85 
    0x1234567890abcdef...)
```

### 6. Certify Product
```clarity
;; Certify the product meets standards
(contract-call? .FairTrade certify-product u1)
```

### 7. Track Supply Chain
```clarity
;; Add supply chain entries
(contract-call? .FairTrade add-supply-chain-entry u1 "Harvesting" "Guatemala" "Beans harvested")
(contract-call? .FairTrade add-supply-chain-entry u1 "Processing" "Guatemala" "Beans processed and dried")
(contract-call? .FairTrade add-supply-chain-entry u1 "Shipping" "Port of Guatemala" "Shipped to US")
```

### 8. Consumer Verification
```clarity
;; Consumers can verify product authenticity
(contract-call? .FairTrade verify-product-authenticity u1 0x1234567890abcdef...)

;; Check fair trade score
(contract-call? .FairTrade get-fair-trade-score u1)
```

## 📱 QR Code Integration

Products include QR code hashes that link to:
- Complete product information
- Producer certification details  
- Fair wage verification
- Labor condition scores
- Environmental impact scores
- Full supply chain history

## 🛡️ Security Features

- **Access Control**: Only authorized certifiers can issue certifications
- **Data Validation**: Scores must be within valid ranges (0-100)
- **Certification Expiry**: Time-bound certifications with validity checks
- **Immutable Records**: All data permanently recorded on blockchain

## 📊 Scoring System

Products receive scores based on:
- **Producer Certification Level** (0-100)
- **Labor Conditions Score** (0-100) 
- **Environmental Score** (0-100)

**Overall Fair Trade Score** = Average of all three scores

Products need ≥70 in all categories for certification.

## 🔍 Testing

Run the test suite:
```bash
clarinet test
```

## 🏗️ Project Structure

```
Fair-Trade-Verification-System/
├── contracts/
│   └── FairTrade.clar
├── tests/
├── settings/
└── Clarinet.toml
```

## 🤝 Contributing

1. Fork the repository
2. Create feature branch
3. Make changes and test
4. Submit pull request

## 📄 License

MIT License - See LICENSE file for details

---

*Building transparency in fair trade, one block at a time* 🌱⛓️

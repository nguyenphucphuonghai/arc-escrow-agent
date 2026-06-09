# ArcEscrowAgent

USDC escrow for two-party agreements on Arc Network. Buyer deposits, seller delivers, arbiter resolves disputes.

## Features
- Create escrow with USDC deposit
- Buyer or arbiter can release to seller
- Seller, arbiter, or timeout triggers refund
- Dispute resolution by arbiter

## Arc Testnet
- Chain ID: 5042002
- RPC: https://rpc.testnet.arc.network
- Explorer: https://testnet.arcscan.app
- Gas: USDC (6 decimals)

## Build & Test
```bash
cd contracts
forge build
forge test -vv
```

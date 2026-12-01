# Anti-Scalp Event Ticketing dApp

This project is a decentralized event ticketing application built on Ethereum (Sepolia).
Attendees can buy primary tickets at face value and resell them peer-to-peer, while the smart contract mathematically enforces an anti-scalping cap (`_resalePrice <= ticketPrice`) so no ticket can ever be listed above its original price.
Only the event organizer can check in attendees at the door and withdraw primary sale funds.

# Live Links
- Live Frontend (GitHub Pages): `https://fhv-2026.github.io/AntiScalperTicket_MelsimY/`
- Sepolia Contract Address: `0xca78F6138B5ACA26f60a338775D28DC2402Ac20d`
- Sepolia Etherscan: https://sepolia.etherscan.io/address/0xca78F6138B5ACA26f60a338775D28DC2402Ac20d
- Demo Video (3–5 min): `https://drive.google.com/file/d/1rHK2FZdZVuOQQPHUjgGn2ZAAnW0hCzxW/view?usp=sharing`

# Key Features
- Primary Ticket Sales: Attendees purchase tickets directly from the smart contract at face value (`0.001 ETH`).
- On-Chain Anti-Scalping: Sellers can list tickets for peer-to-peer resale, but the smart contract automatically reverts any listing priced above the original face value.
- Trustless Secondary Market: Buyers purchase listed resale tickets directly from current owners with instant ETH transfer and ownership update.
- Organizer Controls: Only the event organizer can check in attendees (`checkIn`) and withdraw primary sale funds (`withdraw`).

# Files
- `contracts/AntiScalpTickets.sol` contains the smart contract (primary sales, capped resale, cancellation, secondary purchase, check-in, and withdrawal).
- `ignition/modules/AntiScalpTickets.ts` is the Hardhat Ignition deployment module.
- `abi/AntiScalpTickets.json` contains the compiled contract ABI.
- `index.html` is the browser frontend built with `ethers.js` v6 and MetaMask.

# Tech Stack
- Smart Contract: Solidity (`^0.8.0` / compiled with `0.8.39`), Hardhat 3, Hardhat Ignition
- Network: Ethereum Sepolia Testnet via Infura RPC
- Frontend: Vanilla HTML/CSS/JS + Ethers.js v6 + MetaMask

# Run Locally
From the project directory:
```bash
npm install
npx hardhat build
npx serve .
```

# 📝 MessageBoard Smart Contract

A decentralized message board deployed and verified on **Base Sepolia Testnet**.  
Allows users to post, edit, and delete messages, with moderation features for the contract owner.

---

## 🔗 Deployed Contract

- **Address:** [`0xFD3E49E4a4926aFAf28E19bf608C8B47E9980E74`](https://sepolia.basescan.org/address/0xFD3E49E4a4926aFAf28E19bf608C8B47E9980E74)
- **Network:** Base Sepolia Testnet
- **Status:** ✅ Verified on BaseScan
- **License:** MIT

---

## 📜 Features

- Post, edit, and delete messages (max length: 280 characters)
- Retrieve recent messages or all messages from a specific user
- Owner can ban or unban users
- Message data stored on-chain for transparency
- Events emitted for easy frontend integration

---

## 🛠️ Functions Overview

| Function                     | Description |
|------------------------------|-------------|
| `postMessage(string)`        | Post a new message |
| `editMessage(uint256, string)` | Edit an existing message (author only) |
| `deleteMessage(uint256)`     | Delete a message (author only) |
| `getMessage(uint256)`        | View a specific message |
| `getRecentMessages(uint256)` | Fetch latest active messages |
| `getUserMessages(address)`   | Get all active messages by a user |
| `banUser(address)` *(owner)* | Ban a user from posting |
| `unbanUser(address)` *(owner)* | Lift a user ban |

---

## 🧪 Example Interaction

```solidity
// Post a message
messageBoard.postMessage("Hello, Base Sepolia!");

// Get recent messages
Message[] memory recent = messageBoard.getRecentMessages(5);

// Ban a user (owner only)
messageBoard.banUser(0x123...);
````

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).

```

If you want, I can now prepare a **combined README** that lists **BasicNFTMinter**, **SampleToken**, and **MessageBoard** together with their links and verification status so your GitHub repo looks like a complete portfolio.
```

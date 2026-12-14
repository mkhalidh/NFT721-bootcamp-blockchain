# Khalid NFT Collection - ERC-721

This blockchain bootcamp project implements an ERC-721 NFT collection named **Khalid NFT Collection (KNFT)**. The contract supports owner-controlled minting, individual metadata URIs, burning, global pausing, and account freezing.

The project uses Solidity `0.8.20` and OpenZeppelin Contracts `5.4.0`.

## NFT Lifecycle

```mermaid
flowchart TD
    A([Contract Owner]) -->|Deploys| B[KhalidNFT]
    A -->|mintNFT receiver and metadata URI| B
    B --> C[Assign next token ID]
    C --> D[Safe mint NFT to receiver]
    D --> E[Store token metadata URI]
    E --> F([NFT Owner])
    F -->|Transfer if active and not frozen| G([New Owner])
    F -->|Burn| H[Token removed]
    A -->|Pause or unpause collection| B
    A -->|Freeze or unfreeze account| B
```

## Main Features

- ERC-721 compatible non-fungible tokens.
- Collection name: `Khalid NFT Collection`.
- Collection symbol: `KNFT`.
- Token IDs begin at `1` and increase sequentially.
- Only the contract owner can mint NFTs.
- Every NFT stores its own metadata URI.
- Minting uses `_safeMint()` for receiver compatibility checks.
- Token owners and approved operators can burn NFTs.
- The owner can pause or resume NFT ownership updates.
- The owner can freeze or unfreeze selected wallet addresses.
- Standard ERC-721 interface detection is supported.

## How the Contract Works

1. The deployer becomes the contract owner.
2. The owner calls `mintNFT()` with a receiver address and metadata URI.
3. The contract assigns the next available token ID, beginning with `1`.
4. The NFT is safely minted to the receiver.
5. The supplied metadata URI is stored for that token.
6. The owner can pause all minting, transfers, and burning.
7. A frozen account cannot transfer or burn NFTs it owns.

## Contract Details

### `contracts/KhalidNFT.sol`

`KhalidNFT` combines OpenZeppelin's `ERC721`, `ERC721URIStorage`, `ERC721Burnable`, `ERC721Pausable`, and `Ownable` contracts.

| Component | Purpose |
| --- | --- |
| `nextTokenId` | Stores the ID that will be assigned to the next minted NFT. It starts at `1`. |
| `frozenAccounts` | Records whether a wallet has been frozen by the owner. |
| `constructor()` | Sets the collection name and symbol and assigns ownership to the deployer. |
| `mintNFT(to, uri)` | Safely mints a new NFT with a non-empty metadata URI. Only the owner can call it. |
| `getNextTokenId()` | Returns the token ID that will be used by the next mint. |
| `pause()` | Pauses minting, transfers, and burning. Only the owner can call it. |
| `unpause()` | Resumes NFT operations. Only the owner can call it. |
| `freezeAccount(account)` | Prevents a selected wallet from sending or burning its NFTs. |
| `unfreezeAccount(account)` | Removes the frozen status from a wallet. |
| `_update(to, tokenId, auth)` | Applies pause and sender-freeze checks during ownership changes. |
| `tokenURI(tokenId)` | Returns the metadata URI stored for an NFT. |
| `supportsInterface(interfaceId)` | Reports the ERC interfaces supported by the contract. |

## Project Structure

| File or folder | Purpose |
| --- | --- |
| `contracts/KhalidNFT.sol` | Main ERC-721 NFT contract with minting, metadata, burning, pausing, and account freezing. |
| `.deps/` | OpenZeppelin `5.4.0` contracts and Remix dependency-resolution metadata. |
| `artifacts/` | Generated ABI, bytecode, contract metadata, and compiler build information. |
| `.prettierrc.json` | Formatting configuration for Solidity and other project files. |
| `remix.config.json` | Remix workspace permissions, validation, network, and feature configuration. |
| `README.md` | Project overview, contract documentation, and usage instructions. |

## OpenZeppelin Contracts Used

| Contract | Usage |
| --- | --- |
| `ERC721` | Standard NFT ownership, balances, approvals, and transfers. |
| `ERC721URIStorage` | Stores a separate metadata URI for each token. |
| `ERC721Burnable` | Allows owners and approved operators to burn NFTs. |
| `ERC721Pausable` | Blocks NFT ownership updates while the contract is paused. |
| `Ownable` | Restricts administrative functions to the contract owner. |

## NFT Metadata

Each NFT requires a non-empty metadata URI. An IPFS URI can be supplied during minting:

```text
ipfs://YOUR_METADATA_CID/1.json
```

The referenced JSON metadata can follow the common NFT metadata format:

```json
{
  "name": "Khalid NFT #1",
  "description": "An NFT from the Khalid NFT Collection",
  "image": "ipfs://YOUR_IMAGE_CID"
}
```

Metadata and image files are referenced by URI and are not stored directly inside this repository.

## Deploy and Use in Remix

### 1. Compile

1. Open the project in Remix.
2. Select Solidity compiler `0.8.20` or a compatible `0.8.x` version.
3. Compile `contracts/KhalidNFT.sol`.

### 2. Deploy

1. Open **Deploy & Run Transactions**.
2. Select `KhalidNFT`.
3. Deploy the contract without constructor arguments.
4. The deploying account becomes the owner.

### 3. Mint an NFT

Call `mintNFT()` with:

```text
to:  0xReceiverAddress
uri: ipfs://YOUR_METADATA_CID/1.json
```

The function returns the newly created token ID.

### 4. Read NFT Data

- Call `ownerOf(tokenId)` to read the current owner.
- Call `tokenURI(tokenId)` to read the metadata URI.
- Call `getNextTokenId()` to see the next ID that will be minted.
- Call `balanceOf(owner)` to read an address's NFT balance.

### 5. Transfer or Burn

- Use `safeTransferFrom()` to transfer an NFT.
- Use `approve()` or `setApprovalForAll()` to authorize an operator.
- Use `burn(tokenId)` to permanently remove an NFT.

## Owner Controls

- `mintNFT()` creates new NFTs.
- `pause()` stops minting, transfers, and burning.
- `unpause()` resumes NFT operations.
- `freezeAccount()` blocks outgoing ownership changes from a selected wallet.
- `unfreezeAccount()` restores outgoing ownership changes for that wallet.

## Important Behavior

- The contract has no fixed maximum supply; only the owner controls minting.
- Token IDs are sequential and are not reused after an NFT is burned.
- Minting requires a valid receiver and a non-empty metadata URI.
- A paused contract blocks minting, transfers, and burning.
- A frozen wallet cannot transfer or burn NFTs it owns, but it can still receive an NFT.
- The contract stores metadata URIs, while the metadata content and images remain off-chain.

## License

This project is licensed under the MIT License, as declared in the Solidity source file.

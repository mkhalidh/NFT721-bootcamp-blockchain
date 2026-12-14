
 // SPDX-License-Identifier: MIT
 pragma solidity ^0.8.20;

 import {ERC721} from "@openzeppelin/contracts@5.4.0/token/ERC721/ERC721.sol";
 import {ERC721URIStorage} from "@openzeppelin/contracts@5.4.0/token/ERC721/extensions/ERC721URIStorage.sol";
 import {ERC721Burnable} from "@openzeppelin/contracts@5.4.0/token/ERC721/extensions/ERC721Burnable.sol";
 import {ERC721Pausable} from "@openzeppelin/contracts@5.4.0/token/ERC721/extensions/ERC721Pausable.sol";
 import {Ownable} from "@openzeppelin/contracts@5.4.0/access/Ownable.sol";

 contract KhalidNFT is
     ERC721,
     ERC721URIStorage,
     ERC721Burnable,
     ERC721Pausable,
     Ownable
 {
     uint256 private nextTokenId = 1;

     mapping(address => bool) public frozenAccounts;

     constructor()
         ERC721("Khalid NFT Collection", "KNFT")
         Ownable(msg.sender)
     {}

     // Mint a new NFT with its own IPFS metadata URI
     function mintNFT(
         address to,
         string memory uri
     ) public onlyOwner returns (uint256) {
         require(to != address(0), "Invalid receiver");
         require(bytes(uri).length > 0, "Metadata URI required");

         uint256 tokenId = nextTokenId;
         nextTokenId++;

         _safeMint(to, tokenId);
         _setTokenURI(tokenId, uri);

         return tokenId;
     }

     // Get the ID that will be used for the next NFT
     function getNextTokenId() public view returns (uint256) {
         return nextTokenId;
     }

     // Pause all NFT transfers, minting and burning
     function pause() public onlyOwner {
         _pause();
     }

     function unpause() public onlyOwner {
         _unpause();
     }

     // Freeze a specific wallet
     function freezeAccount(address account) public onlyOwner {
         require(account != address(0), "Invalid address");
         frozenAccounts[account] = true;
     }

     // Unfreeze a specific wallet
     function unfreezeAccount(address account) public onlyOwner {
         frozenAccounts[account] = false;
     }

     // Check frozen account before NFT ownership updates
     function _update(
         address to,
         uint256 tokenId,
         address auth
     )
         internal
         override(ERC721, ERC721Pausable)
         returns (address)
     {
         address from = _ownerOf(tokenId);

         if (from != address(0)) {
             require(
                 !frozenAccounts[from],
                 "Sender account is frozen"
             );
         }

         return super._update(to, tokenId, auth);
     }

     // Return the metadata URI for each NFT
     function tokenURI(uint256 tokenId)
         public
         view
         override(ERC721, ERC721URIStorage)
         returns (string memory)
     {
         return super.tokenURI(tokenId);
     }

     // Required ERC721 interface override
     function supportsInterface(bytes4 interfaceId)
         public
         view
         override(ERC721, ERC721URIStorage)
         returns (bool)
     {
         return super.supportsInterface(interfaceId);
     }
 }

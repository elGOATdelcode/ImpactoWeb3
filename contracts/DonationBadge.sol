// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;
import '@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol';
import '@openzeppelin/contracts/access/Ownable.sol';
import '@openzeppelin/contracts/utils/Strings.sol';
contract DonationBadge is ERC721URIStorage, Ownable {
    using Strings for uint256;
    address public manager;
    uint256 public totalMinted;
    string public metadataBase;
    mapping(uint256=>uint256) public projectOf;
    mapping(uint256=>uint8) public tierOf;
    mapping(address=>uint256[]) private owned;
    event BadgeIssued(address indexed donor,uint256 indexed project,uint8 tier,uint256 tokenId);
    event BadgeRevoked(uint256 indexed tokenId);
    constructor(string memory base) ERC721('Impacto Badges','IMPACT') Ownable(msg.sender) {metadataBase=base;}
    function setManager(address m) external onlyOwner {require(manager==address(0)&&m!=address(0),'Manager locked');manager=m;}
    modifier onlyManager(){require(msg.sender==manager,'Only manager');_;}
    function mintBadge(address donor,uint256 project,uint8 tier) external onlyManager returns(uint256 id){
        id=++totalMinted; projectOf[id]=project;tierOf[id]=tier;owned[donor].push(id);
        uint256 artId=project<5?project:5;
        _mint(donor,id);_setTokenURI(id,string.concat(metadataBase,artId.toString(),'-',uint256(tier).toString(),'.json'));
        emit BadgeIssued(donor,project,tier,id);
    }
    function revoke(uint256 id) external onlyManager { _burn(id);emit BadgeRevoked(id); }
    function tokensOf(address donor) external view returns(uint256[] memory result){
        uint256[] storage ids=owned[donor];uint256 count;
        for(uint256 i;i<ids.length;i++) if(_ownerOf(ids[i])==donor) count++;
        result=new uint256[](count);count=0;
        for(uint256 i;i<ids.length;i++) if(_ownerOf(ids[i])==donor) result[count++]=ids[i];
    }
    function _update(address to,uint256 id,address auth) internal override returns(address){
        require(_ownerOf(id)==address(0)||to==address(0),'Soulbound');return super._update(to,id,auth);
    }
}

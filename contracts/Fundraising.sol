// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;
import '@openzeppelin/contracts/access/AccessControl.sol';
import '@openzeppelin/contracts/utils/ReentrancyGuard.sol';
import './CampaignVault.sol';
import './DonationBadge.sol';
contract Fundraising is AccessControl, ReentrancyGuard {
    bytes32 public constant MANAGER_ROLE=keccak256('MANAGER_ROLE');
    enum Status { Active, Successful, Failed, Cancelled }
    struct Project { string title; string category; string description; string metadataURI; address beneficiary; uint256 goal; uint256 raised; uint256 deadline; uint256 donors; Status status; uint256[3] tiers; }
    CampaignVault public immutable vault;
    DonationBadge public immutable badge;
    Project[] private projects;
    mapping(uint256=>mapping(address=>uint256)) public donated;
    mapping(uint256=>mapping(address=>uint8)) public highestTier;
    mapping(uint256=>mapping(address=>mapping(uint8=>uint256))) public badgeId;
    event ProjectCreated(uint256 indexed project,address indexed beneficiary,string title);
    event Donated(uint256 indexed project,address indexed donor,uint256 amount,uint256 cumulative);
    event ProjectClosed(uint256 indexed project,Status status,uint256 raised);
    event Refunded(uint256 indexed project,address indexed donor,uint256 amount);
    constructor(address v,address b){vault=CampaignVault(v);badge=DonationBadge(b);_grantRole(DEFAULT_ADMIN_ROLE,msg.sender);_grantRole(MANAGER_ROLE,msg.sender);}
    function createProject(string calldata title,string calldata category,string calldata description,string calldata uri,address beneficiary,uint256 goal,uint256 duration,uint256[3] calldata tiers) external onlyRole(MANAGER_ROLE) returns(uint256 id){
        require(bytes(title).length>0&&beneficiary!=address(0)&&goal>0&&duration>0&&duration<=365 days,'Invalid project');
        require(tiers[0]>0&&tiers[0]<tiers[1]&&tiers[1]<tiers[2]&&tiers[2]<=goal,'Invalid tiers');
        id=projects.length;projects.push(Project(title,category,description,uri,beneficiary,goal,0,block.timestamp+duration,0,Status.Active,tiers));emit ProjectCreated(id,beneficiary,title);
    }
    function projectCount() external view returns(uint256){return projects.length;}
    function getProject(uint256 id) public view returns(Project memory){return _project(id);}
    function _project(uint256 id) internal view returns(Project storage p){require(id<projects.length,'Unknown project');return projects[id];}
    function donate(uint256 id,uint256 amount) external nonReentrant {
        Project storage p=_project(id);require(p.status==Status.Active&&block.timestamp<p.deadline,'Campaign closed');require(amount>0,'Invalid amount');
        if(donated[id][msg.sender]==0)p.donors++;
        uint256 cumulative=donated[id][msg.sender]+amount;donated[id][msg.sender]=cumulative;p.raised+=amount;
        vault.deposit(id,msg.sender,amount);
        uint8 level=highestTier[id][msg.sender];
        while(level<3&&cumulative>=p.tiers[level]){level++;badgeId[id][msg.sender][level]=badge.mintBadge(msg.sender,id,level);}
        highestTier[id][msg.sender]=level;emit Donated(id,msg.sender,amount,cumulative);
    }
    function finalize(uint256 id) external nonReentrant {
        Project storage p=_project(id);require(p.status==Status.Active,'Campaign closed');require(block.timestamp>=p.deadline||p.raised>=p.goal,'Campaign running');
        if(p.raised>=p.goal){p.status=Status.Successful;vault.release(id,p.beneficiary);}else{p.status=Status.Failed;}
        emit ProjectClosed(id,p.status,p.raised);
    }
    function cancel(uint256 id) external onlyRole(MANAGER_ROLE) {Project storage p=_project(id);require(p.status==Status.Active&&p.raised<p.goal,'Cannot cancel');p.status=Status.Cancelled;emit ProjectClosed(id,p.status,p.raised);}
    function refund(uint256 id) external nonReentrant {
        Project storage p=_project(id);require(p.status==Status.Failed||p.status==Status.Cancelled,'Refund unavailable');uint256 amount=donated[id][msg.sender];require(amount>0,'Nothing to refund');
        donated[id][msg.sender]=0;uint8 level=highestTier[id][msg.sender];highestTier[id][msg.sender]=0;
        for(uint8 i=1;i<=level;i++){badge.revoke(badgeId[id][msg.sender][i]);delete badgeId[id][msg.sender][i];}
        vault.refund(id,msg.sender,amount);emit Refunded(id,msg.sender,amount);
    }
}

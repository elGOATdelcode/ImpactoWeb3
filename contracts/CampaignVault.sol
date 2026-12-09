// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;
import '@openzeppelin/contracts/token/ERC20/IERC20.sol';
import '@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol';
import '@openzeppelin/contracts/access/Ownable.sol';
import '@openzeppelin/contracts/utils/ReentrancyGuard.sol';
contract CampaignVault is Ownable, ReentrancyGuard {
    using SafeERC20 for IERC20;
    IERC20 public immutable token;
    address public manager;
    mapping(uint256=>uint256) public balanceOfProject;
    uint256 public totalReserved;
    event FundsReleased(uint256 indexed project,address indexed beneficiary,uint256 amount);
    event FundsRefunded(uint256 indexed project,address indexed donor,uint256 amount);
    constructor(address t) Ownable(msg.sender){token=IERC20(t);}
    function setManager(address m) external onlyOwner {require(manager==address(0)&&m!=address(0),'Manager locked');manager=m;}
    modifier onlyManager(){require(msg.sender==manager,'Only manager');_;}
    function deposit(uint256 project,address donor,uint256 amount) external onlyManager nonReentrant {
        token.safeTransferFrom(donor,address(this),amount);balanceOfProject[project]+=amount;totalReserved+=amount;
    }
    function release(uint256 project,address beneficiary) external onlyManager nonReentrant {
        uint256 amount=balanceOfProject[project];require(amount>0,'Empty vault');balanceOfProject[project]=0;totalReserved-=amount;
        token.safeTransfer(beneficiary,amount);emit FundsReleased(project,beneficiary,amount);
    }
    function refund(uint256 project,address donor,uint256 amount) external onlyManager nonReentrant {
        balanceOfProject[project]-=amount;totalReserved-=amount;token.safeTransfer(donor,amount);emit FundsRefunded(project,donor,amount);
    }
}

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;
import '@openzeppelin/contracts/token/ERC20/ERC20.sol';
contract CoCoin is ERC20 {
    uint256 public constant rate = 100000;
    event TokensPurchased(address indexed buyer,uint256 ethPaid,uint256 tokens);
    constructor() ERC20('Impact CoCoin','COCO') {}
    function buyTokens() public payable {
        require(msg.value > 0,'Send ETH');
        uint256 amount = msg.value * rate;
        _mint(msg.sender,amount);
        emit TokensPurchased(msg.sender,msg.value,amount);
    }
    // Testnet-only, non-redeemable credit. ETH is intentionally not withdrawable.
    receive() external payable { buyTokens(); }
}

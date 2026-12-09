require('dotenv').config();
require('@nomicfoundation/hardhat-ethers');
require('@nomicfoundation/hardhat-chai-matchers');
require('@nomicfoundation/hardhat-verify');
require('solidity-coverage');
module.exports={solidity:{version:'0.8.28',settings:{optimizer:{enabled:true,runs:200},viaIR:true}},networks:{localhost:{url:'http://127.0.0.1:8545'},...(process.env.SEPOLIA_RPC_URL?{sepolia:{url:process.env.SEPOLIA_RPC_URL,chainId:11155111,accounts:process.env.DEPLOYER_PRIVATE_KEY?[process.env.DEPLOYER_PRIVATE_KEY]:[]}}:{})},etherscan:{apiKey:process.env.ETHERSCAN_API_KEY||''}};

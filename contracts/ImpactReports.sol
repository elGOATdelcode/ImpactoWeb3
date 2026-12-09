// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;
import '@openzeppelin/contracts/access/AccessControl.sol';
import './Fundraising.sol';
contract ImpactReports is AccessControl {
    bytes32 public constant REVIEWER_ROLE=keccak256('REVIEWER_ROLE');
    enum Status { Pending, Approved, Rejected }
    struct Report {uint256 project;address author;bytes32 hash;string uri;Status status;string note;uint256 submittedAt;}
    Fundraising public immutable fundraising;
    Report[] private reports;
    mapping(bytes32=>bool) public usedHash;
    event ReportSubmitted(uint256 indexed report,uint256 indexed project,address indexed author);
    event ReportReviewed(uint256 indexed report,address indexed reviewer,Status status);
    constructor(address f){fundraising=Fundraising(f);_grantRole(DEFAULT_ADMIN_ROLE,msg.sender);_grantRole(REVIEWER_ROLE,msg.sender);}
    function submit(uint256 project,bytes32 hash,string calldata uri) external returns(uint256 id){
        Fundraising.Project memory p=fundraising.getProject(project);require(p.beneficiary==msg.sender,'Only beneficiary');require(p.status==Fundraising.Status.Successful,'Project not successful');require(hash!=bytes32(0)&&!usedHash[hash]&&bytes(uri).length>0,'Invalid report');
        usedHash[hash]=true;id=reports.length;reports.push(Report(project,msg.sender,hash,uri,Status.Pending,'',block.timestamp));emit ReportSubmitted(id,project,msg.sender);
    }
    function review(uint256 id,bool approved,string calldata note) external onlyRole(REVIEWER_ROLE){
        require(id<reports.length,'Unknown report');Report storage r=reports[id];require(r.status==Status.Pending,'Already reviewed');require(r.author!=msg.sender,'Self review');require(approved||bytes(note).length>0,'Reason required');r.status=approved?Status.Approved:Status.Rejected;r.note=note;emit ReportReviewed(id,msg.sender,r.status);
    }
    function reportCount() external view returns(uint256){return reports.length;}
    function getReport(uint256 id) external view returns(Report memory){return reports[id];}
}

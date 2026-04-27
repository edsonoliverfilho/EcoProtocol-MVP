// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract EcoGovernance is Ownable {
    IERC20 public token;

    struct Proposal {
        string description;
        uint256 voteCount;
        bool executed;
        bool exists;
    }

    mapping(uint256 => Proposal) public proposals;
    mapping(uint256 => mapping(address => bool)) public hasVoted;
    uint256 public proposalCount;

    event ProposalCreated(uint256 proposalId, string description);
    event Voted(uint256 proposalId, address voter, uint256 weight);

    constructor(address _tokenAddress) Ownable(msg.sender) {
        token = IERC20(_tokenAddress);
    }

    // Cria uma nova proposta (Apenas o dono ou quem tem tokens pode, conforme sua regra)
    function createProposal(string memory _description) external {
        proposalCount++;
        proposals[proposalCount] = Proposal(_description, 0, false, true);
        emit ProposalCreated(proposalCount, _description);
    }

    // Vota na proposta utilizando o peso do saldo atual de tokens ECO
    function vote(uint256 _proposalId) external {
        Proposal storage proposal = proposals[_proposalId];
        require(proposal.exists, "Proposta nao existe");
        require(!hasVoted[_proposalId][msg.sender], "Ja votou nesta proposta");

        uint256 weight = token.balanceOf(msg.sender);
        require(weight > 0, "Nao possui tokens para votar");

        proposal.voteCount += weight;
        hasVoted[_proposalId][msg.sender] = true;

        emit Voted(_proposalId, msg.sender, weight);
    }

    // Simula a execucao de uma proposta
    function executeProposal(uint256 _proposalId) external onlyOwner {
        Proposal storage proposal = proposals[_proposalId];
        require(proposal.exists, "Proposta nao existe");
        require(!proposal.executed, "Ja executada");
        
        proposal.executed = true;
    }
}
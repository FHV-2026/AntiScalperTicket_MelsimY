// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AntiScalpTickets {
    // --- State Variables ---
    address public organizer;
    string public eventName;
    uint256 public ticketPrice; // Original face value in wei
    uint256 public maxTickets;
    uint256 public ticketsSold;

    struct Ticket {
        address owner;
        bool isForSale;
        uint256 resalePrice;
        bool isUsed;
    }

    // Maps ticket ID (1, 2, 3...) to its Ticket details
    mapping(uint256 => Ticket) public tickets;

    // --- Events (logged publicly on the blockchain) ---
    event TicketPurchased(uint256 indexed ticketId, address indexed buyer, uint256 price);
    event TicketListed(uint256 indexed ticketId, address indexed seller, uint256 resalePrice);
    event ResaleCancelled(uint256 indexed ticketId, address indexed owner);
    event TicketResold(uint256 indexed ticketId, address indexed seller, address indexed buyer, uint256 price);
    event TicketCheckedIn(uint256 indexed ticketId, address indexed owner);
    event FundsWithdrawn(address indexed organizer, uint256 amount);

    // --- Role Permission ---
    modifier onlyOrganizer() {
        require(msg.sender == organizer, "Heyy! Organizers only");
        _;
    }

    // Runs once when you deploy the contract
    constructor(string memory _eventName, uint256 _ticketPrice, uint256 _maxTickets) {
        organizer = msg.sender;
        eventName = _eventName;
        ticketPrice = _ticketPrice;
        maxTickets = _maxTickets;
    }

    // 1. Primary Sale: Buy a new ticket from the organizer
    function buyTicket() external payable {
        require(ticketsSold < maxTickets, "Event is sold out");
        require(msg.value == ticketPrice, "Please pay the exact ticket price");

        ticketsSold++;
        tickets[ticketsSold] = Ticket({
            owner: msg.sender,
            isForSale: false,
            resalePrice: 0,
            isUsed: false
        });

        emit TicketPurchased(ticketsSold, msg.sender, msg.value);
    }

    // 2. Anti-Scalping Resale: List your ticket at or below original face value
    function listTicketForResale(uint256 _ticketId, uint256 _resalePrice) external {
        require(_ticketId > 0 && _ticketId <= ticketsSold, "Invalid ticket ID");
        Ticket storage ticket = tickets[_ticketId];

        require(ticket.owner == msg.sender, "You do not own this ticket");
        require(!ticket.isUsed, "Ticket has already been used");
        require(_resalePrice > 0, "Price must be greater than 0");
        require(_resalePrice <= ticketPrice, "Anti-scalp rule: price cannot exceed original face value");

        ticket.isForSale = true;
        ticket.resalePrice = _resalePrice;

        emit TicketListed(_ticketId, msg.sender, _resalePrice);
    }

    // 3. Cancel a resale listing
    function cancelResale(uint256 _ticketId) external {
        require(_ticketId > 0 && _ticketId <= ticketsSold, "Invalid ticket ID");
        Ticket storage ticket = tickets[_ticketId];

        require(ticket.owner == msg.sender, "You do not own this ticket");
        require(ticket.isForSale, "Ticket is not listed for sale");

        ticket.isForSale = false;
        ticket.resalePrice = 0;

        emit ResaleCancelled(_ticketId, msg.sender);
    }

    // 4. Secondary Sale: Buy a listed ticket directly from another user
    function buyResaleTicket(uint256 _ticketId) external payable {
        require(_ticketId > 0 && _ticketId <= ticketsSold, "Invalid ticket ID");
        Ticket storage ticket = tickets[_ticketId];

        require(ticket.isForSale, "Ticket is not for sale");
        require(!ticket.isUsed, "Ticket has already been used");
        require(msg.sender != ticket.owner, "You cannot buy your own ticket");
        require(msg.value == ticket.resalePrice, "Please pay the exact resale price");

        address previousOwner = ticket.owner;

        // Update state BEFORE sending ETH (prevents reentrancy attacks)
        ticket.owner = msg.sender;
        ticket.isForSale = false;
        ticket.resalePrice = 0;

        // Pay the previous owner
        (bool sent, ) = payable(previousOwner).call{value: msg.value}("");
        require(sent, "Failed to pay the seller");

        emit TicketResold(_ticketId, previousOwner, msg.sender, msg.value);
    }

    // 5. Door Check-In: Organizer marks a ticket as used
    function checkIn(uint256 _ticketId) external onlyOrganizer {
        require(_ticketId > 0 && _ticketId <= ticketsSold, "Invalid ticket ID");
        Ticket storage ticket = tickets[_ticketId];

        require(!ticket.isUsed, "Ticket is already checked in");

        ticket.isUsed = true;
        ticket.isForSale = false;
        ticket.resalePrice = 0;

        emit TicketCheckedIn(_ticketId, ticket.owner);
    }

    // 6. Organizer withdraws ETH earned from primary ticket sales
    function withdraw() external onlyOrganizer {
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds to withdraw");

        (bool sent, ) = payable(organizer).call{value: balance}("");
        require(sent, "Withdrawal failed");

        emit FundsWithdrawn(organizer, balance);
    }
}
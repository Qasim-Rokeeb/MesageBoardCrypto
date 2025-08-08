// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract MessageBoard {
    // State variables
    address public owner;
    uint256 public messageCount;
    uint256 public constant MAX_MESSAGE_LENGTH = 280;
    
    // Struct to represent a message
    struct Message {
        uint256 id;
        address author;
        string content;
        uint256 timestamp;
        bool isActive;
    }
    
    // Mappings for efficient data storage
    mapping(uint256 => Message) public messages;
    mapping(address => uint256[]) public userMessages;
    mapping(address => bool) public bannedUsers;
    
    // Events for frontend listening
    event MessagePosted(
        uint256 indexed messageId,
        address indexed author,
        string content,
        uint256 timestamp
    );
    
    event MessageEdited(
        uint256 indexed messageId,
        address indexed author,
        string newContent
    );
    
    event MessageDeleted(
        uint256 indexed messageId,
        address indexed author
    );
    
    event UserBanned(address indexed user);
    event UserUnbanned(address indexed user);
    
    // Modifiers for access control
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can perform this action");
        _;
    }
    
    modifier notBanned() {
        require(!bannedUsers[msg.sender], "User is banned");
        _;
    }
    
    modifier validMessage(string memory _content) {
        require(bytes(_content).length > 0, "Message cannot be empty");
        require(bytes(_content).length <= MAX_MESSAGE_LENGTH, "Message too long");
        _;
    }
    
    modifier messageExists(uint256 _messageId) {
        require(_messageId < messageCount, "Message does not exist");
        require(messages[_messageId].isActive, "Message has been deleted");
        _;
    }
    
    modifier onlyAuthor(uint256 _messageId) {
        require(messages[_messageId].author == msg.sender, "Only author can modify this message");
        _;
    }
    
    // Constructor
    constructor() {
        owner = msg.sender;
        messageCount = 0;
    }
    
    // Main functions
    function postMessage(string memory _content) 
        external 
        notBanned 
        validMessage(_content) 
    {
        uint256 messageId = messageCount;
        
        messages[messageId] = Message({
            id: messageId,
            author: msg.sender,
            content: _content,
            timestamp: block.timestamp,
            isActive: true
        });
        
        userMessages[msg.sender].push(messageId);
        messageCount++;
        
        emit MessagePosted(messageId, msg.sender, _content, block.timestamp);
    }
    
    function editMessage(uint256 _messageId, string memory _newContent)
        external
        messageExists(_messageId)
        onlyAuthor(_messageId)
        validMessage(_newContent)
    {
        messages[_messageId].content = _newContent;
        emit MessageEdited(_messageId, msg.sender, _newContent);
    }
    
    function deleteMessage(uint256 _messageId)
        external
        messageExists(_messageId)
        onlyAuthor(_messageId)
    {
        messages[_messageId].isActive = false;
        emit MessageDeleted(_messageId, msg.sender);
    }
    
    // View functions
    function getMessage(uint256 _messageId)
        external
        view
        messageExists(_messageId)
        returns (Message memory)
    {
        return messages[_messageId];
    }
    
    function getRecentMessages(uint256 _count)
        external
        view
        returns (Message[] memory)
    {
        require(_count > 0, "Count must be greater than 0");
        
        uint256 actualCount = _count > messageCount ? messageCount : _count;
        Message[] memory recentMessages = new Message[](actualCount);
        
        uint256 found = 0;
        for (uint256 i = messageCount; i > 0 && found < actualCount; i--) {
            if (messages[i - 1].isActive) {
                recentMessages[found] = messages[i - 1];
                found++;
            }
        }
        
        // Resize the array to match found messages
        Message[] memory result = new Message[](found);
        for (uint256 i = 0; i < found; i++) {
            result[i] = recentMessages[i];
        }
        
        return result;
    }
    
    function getUserMessages(address _user)
        external
        view
        returns (Message[] memory)
    {
        uint256[] memory userMessageIds = userMessages[_user];
        uint256 activeCount = 0;
        
        // Count active messages
        for (uint256 i = 0; i < userMessageIds.length; i++) {
            if (messages[userMessageIds[i]].isActive) {
                activeCount++;
            }
        }
        
        Message[] memory userActiveMessages = new Message[](activeCount);
        uint256 index = 0;
        
        // Populate with active messages
        for (uint256 i = 0; i < userMessageIds.length; i++) {
            if (messages[userMessageIds[i]].isActive) {
                userActiveMessages[index] = messages[userMessageIds[i]];
                index++;
            }
        }
        
        return userActiveMessages;
    }
    
    function getUserMessageCount(address _user) external view returns (uint256) {
        uint256 count = 0;
        uint256[] memory userMessageIds = userMessages[_user];
        
        for (uint256 i = 0; i < userMessageIds.length; i++) {
            if (messages[userMessageIds[i]].isActive) {
                count++;
            }
        }
        
        return count;
    }
    
    // Admin functions
    function banUser(address _user) external onlyOwner {
        require(_user != owner, "Cannot ban the owner");
        bannedUsers[_user] = true;
        emit UserBanned(_user);
    }
    
    function unbanUser(address _user) external onlyOwner {
        bannedUsers[_user] = false;
        emit UserUnbanned(_user);
    }
    
    function isUserBanned(address _user) external view returns (bool) {
        return bannedUsers[_user];
    }
    
    // Emergency function to transfer ownership
    function transferOwnership(address _newOwner) external onlyOwner {
        require(_newOwner != address(0), "New owner cannot be zero address");
        owner = _newOwner;
    }
}
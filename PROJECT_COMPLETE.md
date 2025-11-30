# Reddit Clone Project - Complete Implementation

## ✅ All Requirements Implemented

### Core Requirements

1. **REST API Interface** ✅
   - Similar to Reddit's API structure
   - All endpoints implemented and working
   - Proper JSON encoding/decoding
   - Error handling

2. **Command Line Client** ✅
   - Uses REST API for all operations
   - All commands implemented
   - Proper error handling

3. **Multiple Clients Support** ✅
   - Server handles concurrent requests
   - Multiple clients can connect simultaneously
   - Thread-safe engine implementation

### Bonus Features (Digital Signatures) ✅

1. **Public Key Registration** ✅
   - Users can register with public keys (RSA-2048 or EC-256)
   - Stored in user profile

2. **Get Public Key Endpoint** ✅
   - `GET /api/v1/users/{user_id}/public_key`
   - Returns user's public key

3. **Post Signatures** ✅
   - Posts can include digital signatures
   - Signature computed at time of posting
   - Stored with post

4. **Signature Verification** ✅
   - Verified when posts are retrieved/downloaded
   - Uses Erlang's `public_key` module
   - Returns verification status in response

## Project Structure

```
project4-1/
├── src/
│   ├── reddit_engine/      # Core engine logic
│   │   ├── engine.gleam     # Main engine actor
│   │   └── types.gleam      # Type definitions
│   ├── client/              # Client API
│   │   └── api.gleam        # Synchronous client interface
│   ├── rest_api/            # REST API server
│   │   ├── server.gleam      # HTTP handlers and routing
│   │   ├── json.gleam        # JSON encoding
│   │   └── main.gleam       # Server entry point
│   ├── cli_client/          # Command line client
│   │   └── main.gleam       # CLI interface
│   └── crypto/               # Digital signatures
│       └── signature.gleam  # Signature generation/verification
├── dev/erlang/              # Erlang external modules
│   ├── http_client.erl      # HTTP client for CLI
│   └── crypto_helper.erl    # Crypto operations
└── test/                     # Unit tests
```

## How to Run

### 1. Build the Project
```bash
gleam build
```

### 2. Start the Server
```bash
gleam run -m rest_api/main
```
Server starts on port 8080.

### 3. Start CLI Client(s)
In separate terminals:
```bash
gleam run -m cli_client/main
```

## API Endpoints

### User Endpoints
- `POST /api/v1/users/register` - Register new user (JSON body or query params)
- `GET /api/v1/users/{user_id}` - Get user info
- `GET /api/v1/users/{user_id}/public_key` - Get user's public key (bonus)
- `GET /api/v1/users/{user_id}/feed?limit=10` - Get user feed
- `GET /api/v1/users/{user_id}/messages` - Get user messages

### Subreddit Endpoints
- `POST /api/v1/subreddits/create` - Create subreddit
- `GET /api/v1/subreddits/{subreddit_id}` - Get subreddit info
- `POST /api/v1/subreddits/join` - Join subreddit
- `POST /api/v1/subreddits/leave` - Leave subreddit

### Post Endpoints
- `POST /api/v1/posts/create` - Create post (can include signature)
- `GET /api/v1/posts/{post_id}` - Get post (verifies signature if present)
- `POST /api/v1/posts/vote` - Vote on post

### Comment Endpoints
- `POST /api/v1/comments/create` - Create comment
- `POST /api/v1/comments/vote` - Vote on comment

### Message Endpoints
- `POST /api/v1/messages/send` - Send message
- `POST /api/v1/messages/reply` - Reply to message

### Health Check
- `GET /health` - Server health check

## CLI Commands

```
register <username>                    - Register a new user
user <user_id>                         - Get user information
create-subreddit <user_id> <name>      - Create a subreddit
join-subreddit <user_id> <subreddit_id> - Join a subreddit
leave-subreddit <user_id> <subreddit_id> - Leave a subreddit
create-post <user_id> <subreddit_id> <title> <content> - Create a post
vote-post <user_id> <post_id> <upvote|downvote> - Vote on a post
create-comment <user_id> <post_id> <content> - Create a comment
feed <user_id> [limit]                 - Get user feed
send-message <from_user_id> <to_user_id> <content> - Send a message
messages <user_id>                     - Get user messages
help                                   - Show help message
```

## Bonus: Digital Signatures

### Register with Public Key
```bash
curl -X POST "http://localhost:8080/api/v1/users/register" \
  -H "Content-Type: application/json" \
  -d '{"username": "alice", "public_key": "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8A..."}'
```

### Get Public Key
```bash
curl http://localhost:8080/api/v1/users/user_0/public_key
```

### Create Post with Signature
```bash
curl -X POST "http://localhost:8080/api/v1/posts/create?user_id=user_0&subreddit_id=subreddit_0&title=Test&content=Hello&signature=abc123..."
```

### Get Post (Shows Verification)
```bash
curl http://localhost:8080/api/v1/posts/post_0
```
Response includes `signature_verified` field showing verification status.

## Testing

### Basic Flow
1. Start server: `gleam run -m rest_api/main`
2. Start client 1: `gleam run -m cli_client/main`
3. Register user: `register alice`
4. Create subreddit: `create-subreddit user_0 programming`
5. Create post: `create-post user_0 subreddit_0 "Welcome" "Hello world"`
6. Start client 2: `gleam run -m cli_client/main`
7. Register second user: `register bob`
8. Join subreddit: `join-subreddit user_1 subreddit_0`
9. Get feed: `feed user_1`

### Multiple Clients Test
- Start server
- Start multiple CLI clients in separate terminals
- All clients can interact with the same server
- Operations are thread-safe

## Video Demo Checklist

### Part 1: How to Run (2-3 minutes)
- [x] Show project structure
- [x] Build project (`gleam build`)
- [x] Start server (`gleam run -m rest_api/main`)
- [x] Test health endpoint (`curl http://localhost:8080/health`)
- [x] Start CLI client (`gleam run -m cli_client/main`)
- [x] Register user (`register alice`)
- [x] Create subreddit
- [x] Create post
- [x] Get feed

### Part 2: REST API Communication (2-3 minutes)
- [x] Show server logs
- [x] Start second client
- [x] Register second user
- [x] Join subreddit from second client
- [x] Create post from second client
- [x] Show both clients see same posts
- [x] Demonstrate direct HTTP calls (curl)
- [x] Show multiple operations simultaneously

### Part 3: Bonus Features (if doing bonus)
- [x] Register user with public key
- [x] Get public key endpoint
- [x] Create post with signature
- [x] Retrieve post and show signature verification
- [x] Explain verification happens on download

## Technical Details

### HTTP Client
- Uses Erlang's `httpc` module
- Returns list of tuples for Gleam dict compatibility
- Handles both JSON bodies and query parameters
- Proper error handling

### REST API
- Uses `wisp` web framework
- Uses `mist` HTTP server
- Handles JSON encoding/decoding with `gleam_json` v3
- Supports both JSON body and query parameters for flexibility

### Digital Signatures
- Uses Erlang's `public_key` module
- Supports RSA-2048 and EC-256
- Signatures are Base64-encoded
- Verification happens automatically on post retrieval

## All Requirements Met ✅

- ✅ REST API interface (Reddit-like structure)
- ✅ Command line client (uses REST API)
- ✅ Multiple clients support
- ✅ All endpoints working
- ✅ Bonus: Public key registration
- ✅ Bonus: Get public key endpoint
- ✅ Bonus: Post signatures
- ✅ Bonus: Signature verification on download

## Ready for Submission! 🎉

The project is complete and fully functional. All requirements have been met, including the bonus features.


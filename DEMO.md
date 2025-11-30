# Reddit Clone - Demo Guide

## Project Requirements Status

### ✅ Core Requirements
1. **REST API Interface** - ✅ Implemented (similar to Reddit's API structure)
2. **Command Line Client** - ✅ Implemented (uses REST API for all operations)
3. **Multiple Clients Support** - ✅ Works with multiple simultaneous clients
4. **Video Demo** - Ready to record

### ✅ Bonus Features (Digital Signatures)
1. **Public Key Registration** - ✅ Users can register with public keys
2. **Get Public Key Endpoint** - ✅ `GET /api/v1/users/{user_id}/public_key`
3. **Post Signatures** - ✅ Posts can include digital signatures
4. **Signature Verification** - ✅ Verified when posts are retrieved/downloaded

## How to Run

### Step 1: Build the Project
```bash
gleam build
```

### Step 2: Start the Server
```bash
gleam run -m rest_api/main
```
Server starts on port 8080. You should see:
```
Starting REST API server on port 8080
Server started successfully
```

### Step 3: Test Server Health
In another terminal:
```bash
curl http://localhost:8080/health
```
Expected: `OK`

### Step 4: Start CLI Client
In another terminal:
```bash
gleam run -m cli_client/main
```

## Demo Commands

### Basic Operations

1. **Register User**
   ```
   register alice
   ```
   Response: User ID (e.g., `user_0`)

2. **Get User Info**
   ```
   user user_0
   ```

3. **Create Subreddit**
   ```
   create-subreddit user_0 programming
   ```
   Response: Subreddit ID (e.g., `subreddit_0`)

4. **Join Subreddit**
   ```
   join-subreddit user_1 subreddit_0
   ```

5. **Create Post**
   ```
   create-post user_0 subreddit_0 "Welcome" "This is a great subreddit!"
   ```

6. **Get Feed**
   ```
   feed user_0
   ```

7. **Vote on Post**
   ```
   vote-post user_0 post_0 upvote
   ```

8. **Create Comment**
   ```
   create-comment user_1 post_0 "Great post!"
   ```

9. **Send Message**
   ```
   send-message user_0 user_1 "Hello!"
   ```

10. **Get Messages**
    ```
    messages user_1
    ```

### Bonus: Digital Signatures

1. **Register with Public Key** (via HTTP)
   ```bash
   curl -X POST "http://localhost:8080/api/v1/users/register?username=dave&public_key=rsa_key_abc123"
   ```

2. **Get Public Key**
   ```bash
   curl http://localhost:8080/api/v1/users/user_3/public_key
   ```

3. **Create Post with Signature** (via HTTP)
   ```bash
   curl -X POST "http://localhost:8080/api/v1/posts/create?user_id=user_3&subreddit_id=subreddit_0&title=Signed%20Post&content=This%20is%20signed&signature=sig_xyz789"
   ```

4. **Get Post (Shows Verification)**
   ```bash
   curl http://localhost:8080/api/v1/posts/post_2
   ```
   Response includes `signature_verified` field showing verification status.

## REST API Endpoints

### User Endpoints
- `POST /api/v1/users/register` - Register new user
- `GET /api/v1/users/{user_id}` - Get user info
- `GET /api/v1/users/{user_id}/public_key` - Get user's public key (bonus)
- `GET /api/v1/users/{user_id}/feed?limit=10` - Get user feed
- `GET /api/v1/users/{user_id}/messages` - Get user messages

### Subreddit Endpoints
- `GET /api/v1/subreddits/{subreddit_id}` - Get subreddit info
- `POST /api/v1/subreddits/create` - Create subreddit
- `POST /api/v1/subreddits/join` - Join subreddit
- `POST /api/v1/subreddits/leave` - Leave subreddit

### Post Endpoints
- `GET /api/v1/posts/{post_id}` - Get post (verifies signature if present)
- `POST /api/v1/posts/create` - Create post (can include signature)
- `POST /api/v1/posts/vote` - Vote on post

### Comment Endpoints
- `POST /api/v1/comments/create` - Create comment
- `POST /api/v1/comments/vote` - Vote on comment

### Message Endpoints
- `POST /api/v1/messages/send` - Send message
- `POST /api/v1/messages/reply` - Reply to message

### Health Check
- `GET /health` - Server health check

## Video Demo Checklist

### Part 1: How to Run (2-3 minutes)
- [ ] Show project structure
- [ ] Start server (`gleam run -m rest_api/main`)
- [ ] Test health endpoint
- [ ] Start CLI client (`gleam run -m cli_client/main`)
- [ ] Register user
- [ ] Create subreddit
- [ ] Create post
- [ ] Get feed

### Part 2: REST API Communication (2-3 minutes)
- [ ] Show server logs
- [ ] Start second client
- [ ] Register second user
- [ ] Join subreddit from second client
- [ ] Create post from second client
- [ ] Show both clients see same posts
- [ ] Demonstrate direct HTTP calls (curl)
- [ ] Show multiple operations simultaneously

### Part 3: Bonus Features (if doing bonus)
- [ ] Register user with public key
- [ ] Get public key endpoint
- [ ] Create post with signature
- [ ] Retrieve post and show signature verification
- [ ] Explain verification happens on download

## Notes

- All POST endpoints (except registration) use query parameters
- Registration accepts both JSON body and query parameters
- Signature verification happens automatically when posts are retrieved
- Multiple clients can connect simultaneously
- Server handles all requests concurrently


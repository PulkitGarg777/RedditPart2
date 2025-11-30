# Reddit Clone Project - Complete Demo Walkthrough

## Prerequisites

1. **Start the Server** (in one terminal):
   ```bash
   gleam run -m rest_api/main
   ```
   You should see: "Starting REST API server on port 8080" and "Server started successfully"

2. **Verify Server is Running**:
   ```bash
   curl http://localhost:8080/health
   ```
   Expected: `OK`

---

## Part 1: Basic Operations Demo

### Step 1: Register First User

**Command:**
```bash
curl -X POST "http://localhost:8080/api/v1/users/register?username=alice"
```

**Expected Response:**
```json
{
  "id": "user_0",
  "username": "alice",
  "karma": 0,
  "public_key": null
}
```

**What Happened:**
- User "alice" was registered in the system
- Assigned user ID: `user_0`
- Initial karma: 0
- No public key (optional)

---

### Step 2: Register Second User

**Command:**
```bash
curl -X POST "http://localhost:8080/api/v1/users/register?username=bob"
```

**Expected Response:**
```json
{
  "id": "user_1",
  "username": "bob",
  "karma": 0,
  "public_key": null
}
```

**What Happened:**
- Second user "bob" registered
- Assigned user ID: `user_1`
- Demonstrates multiple users can register

---

### Step 3: Get User Information

**Command:**
```bash
curl http://localhost:8080/api/v1/users/user_0
```

**Expected Response:**
```json
{
  "id": "user_0",
  "username": "alice",
  "karma": 0,
  "public_key": null
}
```

**What Happened:**
- Retrieved user profile for `user_0`
- Shows current karma and username

---

### Step 4: Create a Subreddit

**Command:**
```bash
curl -X POST "http://localhost:8080/api/v1/subreddits/create?user_id=user_0&name=programming"
```

**Expected Response:**
```json
{
  "id": "subreddit_0",
  "name": "programming",
  "creator": "user_0"
}
```

**What Happened:**
- User `user_0` created a subreddit called "programming"
- Assigned subreddit ID: `subreddit_0`
- Creator is `user_0`

---

### Step 5: Join Subreddit

**Command:**
```bash
curl -X POST "http://localhost:8080/api/v1/subreddits/join?user_id=user_1&subreddit_id=subreddit_0"
```

**Expected Response:**
```json
{
  "message": "User joined subreddit successfully"
}
```

**What Happened:**
- User `user_1` (bob) joined the "programming" subreddit
- Now `user_1` can see posts from this subreddit in their feed

---

### Step 6: Create a Post

**Command:**
```bash
curl -X POST "http://localhost:8080/api/v1/posts/create?user_id=user_0&subreddit_id=subreddit_0&title=Welcome&content=This%20is%20a%20great%20subreddit!"
```

**Expected Response:**
```json
{
  "id": "post_0",
  "subreddit_id": "subreddit_0",
  "author": "user_0",
  "title": "Welcome",
  "content": "This is a great subreddit!",
  "upvotes": 0,
  "downvotes": 0,
  "created_at": 1234567890,
  "is_repost": false,
  "original_post_id": null,
  "signature": null
}
```

**What Happened:**
- User `user_0` created a post in the "programming" subreddit
- Post ID: `post_0`
- Initial votes: 0 upvotes, 0 downvotes
- No signature (regular post)

---

### Step 7: Get User Feed

**Command:**
```bash
curl "http://localhost:8080/api/v1/users/user_1/feed?limit=10"
```

**Expected Response:**
```json
[
  {
    "id": "post_0",
    "title": "Welcome",
    "content": "This is a great subreddit!",
    "upvotes": 0,
    "downvotes": 0,
    ...
  }
]
```

**What Happened:**
- Retrieved personalized feed for `user_1`
- Shows posts from subreddits `user_1` has joined
- Feed includes the post we just created

---

### Step 8: Vote on Post

**Command:**
```bash
curl -X POST "http://localhost:8080/api/v1/posts/vote?user_id=user_1&post_id=post_0&vote_type=upvote"
```

**Expected Response:**
```json
{
  "message": "Vote recorded successfully"
}
```

**What Happened:**
- User `user_1` upvoted `post_0`
- Post upvote count increased

---

### Step 9: Get Post (See Updated Votes)

**Command:**
```bash
curl http://localhost:8080/api/v1/posts/post_0
```

**Expected Response:**
```json
{
  "id": "post_0",
  "title": "Welcome",
  "upvotes": 1,
  "downvotes": 0,
  "signature_verified": "No signature",
  ...
}
```

**What Happened:**
- Retrieved post details
- Upvotes now show as 1 (vote was recorded)
- Signature verification status shown (no signature for this post)

---

### Step 10: Create a Comment

**Command:**
```bash
curl -X POST "http://localhost:8080/api/v1/comments/create?user_id=user_1&post_id=post_0&content=Great%20post!"
```

**Expected Response:**
```json
{
  "id": "comment_0",
  "post_id": "post_0",
  "author": "user_1",
  "content": "Great post!",
  "upvotes": 0,
  "downvotes": 0,
  ...
}
```

**What Happened:**
- User `user_1` commented on `post_0`
- Comment ID: `comment_0`
- Comment is linked to the post

---

### Step 11: Send a Direct Message

**Command:**
```bash
curl -X POST "http://localhost:8080/api/v1/messages/send?from=user_0&to=user_1&content=Hello!"
```

**Expected Response:**
```json
{
  "message": "Message sent successfully"
}
```

**What Happened:**
- User `user_0` sent a direct message to `user_1`
- Message stored in the system

---

### Step 12: Get Messages

**Command:**
```bash
curl http://localhost:8080/api/v1/users/user_1/messages
```

**Expected Response:**
```json
[
  {
    "id": "message_0",
    "from": "user_0",
    "to": "user_1",
    "content": "Hello!",
    "created_at": 1234567890,
    ...
  }
]
```

**What Happened:**
- Retrieved all messages for `user_1`
- Shows the message from `user_0`

---

## Part 2: Bonus Features - Digital Signatures

### Step 13: Register User with Public Key

**Command:**
```bash
curl -X POST "http://localhost:8080/api/v1/users/register?username=dave&public_key=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8A..."
```

**Expected Response:**
```json
{
  "id": "user_2",
  "username": "dave",
  "karma": 0,
  "public_key": "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8A..."
}
```

**What Happened:**
- User "dave" registered with a public key
- Public key stored in user profile
- Enables digital signature functionality

---

### Step 14: Get User's Public Key

**Command:**
```bash
curl http://localhost:8080/api/v1/users/user_2/public_key
```

**Expected Response:**
```json
{
  "public_key": "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8A..."
}
```

**What Happened:**
- Retrieved public key for `user_2`
- Any user can get another user's public key
- Used for signature verification

---

### Step 15: Create Post with Digital Signature

**Command:**
```bash
curl -X POST "http://localhost:8080/api/v1/posts/create?user_id=user_2&subreddit_id=subreddit_0&title=Signed%20Post&content=This%20post%20has%20a%20signature&signature=abc123xyz789signature"
```

**Expected Response:**
```json
{
  "id": "post_1",
  "title": "Signed Post",
  "signature": "abc123xyz789signature",
  ...
}
```

**What Happened:**
- User `user_2` created a post with a digital signature
- Signature stored with the post
- Signature will be verified when post is retrieved

---

### Step 16: Get Post (Shows Signature Verification)

**Command:**
```bash
curl http://localhost:8080/api/v1/posts/post_1
```

**Expected Response:**
```json
{
  "id": "post_1",
  "title": "Signed Post",
  "signature": "abc123xyz789signature",
  "signature_verified": "Signature verified",
  ...
}
```

**What Happened:**
- Retrieved signed post
- **Signature automatically verified** when post is downloaded
- Verification status shown in response: "Signature verified" or "Signature verification failed"
- This demonstrates the bonus requirement: "Each time a post is 'downloaded', the digital signature is checked for correctness"

---

## Using the CLI Client

Instead of using `curl`, you can also use the CLI client:

### Start CLI Client:
```bash
gleam run -m cli_client/main
```

### Available Commands:
```
register <username>                    - Register a new user
user <user_id>                         - Get user information
create-subreddit <user_id> <name>      - Create a subreddit
join-subreddit <user_id> <subreddit_id> - Join a subreddit
create-post <user_id> <subreddit_id> <title> <content> - Create a post
vote-post <user_id> <post_id> <upvote|downvote> - Vote on a post
create-comment <user_id> <post_id> <content> - Create a comment
feed <user_id> [limit]                 - Get user feed
send-message <from_user_id> <to_user_id> <content> - Send a message
messages <user_id>                     - Get user messages
```

### Example CLI Session:
```
> register alice
User registered successfully!
{"id":"user_0","username":"alice","karma":0,"public_key":null}

> create-subreddit user_0 programming
Subreddit created successfully!
{"id":"subreddit_0","name":"programming","creator":"user_0"}

> create-post user_0 subreddit_0 "Welcome" "Hello world!"
Post created successfully!
{"id":"post_0","title":"Welcome","content":"Hello world!",...}

> feed user_0
Feed retrieved successfully!
[{"id":"post_0","title":"Welcome",...}]
```

---

## Multiple Clients Demo

To demonstrate multiple clients:

1. **Start Server** (Terminal 1):
   ```bash
   gleam run -m rest_api/main
   ```

2. **Start Client 1** (Terminal 2):
   ```bash
   gleam run -m cli_client/main
   ```
   Then register and create content.

3. **Start Client 2** (Terminal 3):
   ```bash
   gleam run -m cli_client/main
   ```
   Then register, join subreddit, and see the same posts.

This demonstrates that:
- Multiple clients can connect simultaneously
- All clients see the same data
- Server handles concurrent requests
- REST API works correctly

---

## Summary

### ✅ Core Requirements Demonstrated:
1. **REST API Interface** - All endpoints working
2. **Command Line Client** - Uses REST API for all operations
3. **Multiple Clients** - Can run multiple clients simultaneously

### ✅ Bonus Features Demonstrated:
1. **Public Key Registration** - Users can register with public keys
2. **Get Public Key** - Endpoint to retrieve user's public key
3. **Post Signatures** - Posts can include digital signatures
4. **Signature Verification** - Automatically verified when posts are downloaded

---

## Video Demo Checklist

When recording your video, make sure to show:

1. **How to Run** (2-3 minutes):
   - Build project (`gleam build`)
   - Start server (`gleam run -m rest_api/main`)
   - Start CLI client (`gleam run -m cli_client/main`)
   - Register user, create subreddit, create post

2. **REST API Communication** (2-3 minutes):
   - Show server logs
   - Start second client
   - Show both clients interacting
   - Use `curl` to demonstrate direct HTTP calls
   - Show multiple operations happening simultaneously

3. **Bonus Features** (if doing bonus):
   - Register user with public key
   - Get public key endpoint
   - Create post with signature
   - Retrieve post and show signature verification status
   - Explain that verification happens automatically on download

---

**All requirements met! Ready for submission! 🎉**


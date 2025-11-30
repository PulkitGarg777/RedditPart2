# Reddit Clone - Actor Model Implementation in Gleam

A distributed Reddit-like social media platform implemented using the actor model in Gleam. This project demonstrates a distributed system with a single engine process handling requests from multiple client processes.

## Team Members:

1. Pulkit Garg (UFID:31125456)
2. Samarth Vinayaka (UFID:99665198)

## Features

### Core Functionality

- User registration and management
- Sub-reddit creation, joining, and leaving
- Posting and commenting (hierarchical comments)
- Upvote/downvote with karma calculation
- Feed generation from subscribed sub-reddits
- Direct messaging with reply support
- Repost functionality (10% of posts)

### Architecture

- **Actor Model**: Single engine process using Gleam's actor model (process-based concurrency)
- **Message Passing**: All operations use asynchronous message passing
- **Separation of Concerns**: Engine and clients are in separate processes

### Simulator Features

- Multiple simulated users (configurable)
- Connection/disconnection simulation (users periodically disconnect/reconnect)
- Zipf distribution for sub-reddit membership (popular sub-reddits have more members)
- Zipf-based post distribution (popular sub-reddits get more posts)
- Performance metrics collection
- Random user activities (feed fetching, messaging, etc.)

## Requirements

- **Gleam**: 0.32 or later
- **Erlang/OTP**: 24 or later

Install Gleam from: https://gleam.run/getting-started/

## Building

```bash
gleam build
```

## Running

### Run the Main Simulator

The main simulator creates users, sub-reddits, posts, comments, and votes, then reports performance metrics:

```bash
gleam run -m tester
```

This will:

1. Register users (concurrently)
2. Create sub-reddits
3. Users join sub-reddits (Zipf distribution - popular subreddits have more members)
4. Create posts (more posts in popular sub-reddits via Zipf, 10% are reposts)
5. Create comments (hierarchical)
6. Cast votes on posts
7. Send direct messages
8. Simulate connection/disconnection cycles with random activities (feed fetching, messaging, voting)
9. Report comprehensive performance metrics

### Run the Engine Standalone

To run just the engine (for testing or integration):

```bash
gleam run -m reddit_engine/main
```

## Configuration

You can modify simulation parameters in `src/tester/main.gleam`:

```gleam
let metrics = simulator.run_simulation(
  num_users: 100,        // Number of users to simulate
  num_subreddits: 10,    // Number of sub-reddits to create
  posts_per_subreddit: 5, // Base number of posts per sub-reddit (before Zipf scaling)
  zipf_parameter: 1.0,   // Zipf distribution parameter (s) - higher = more skewed
)
```

**Note**: For testing with thousands of users, increase `num_users` accordingly. The simulator spawns concurrent client processes for scalability.

## System Specifications

The following is the CPU/system specification for the machine used to run the simulator during the last performance run:

```text
CPU: AMD Ryzen 5 4600H with Radeon Graphics
Base speed: 3.00 GHz
Sockets: 1
Cores: 6
Logical processors: 12
Virtualization: Enabled
L1 cache: 384 KB
L2 cache: 3.0 MB
L3 cache: 8.0 MB
```

## Architecture Details

### Dependencies & modules used

Important packages declared in `gleam.toml` and key modules used in this project:

- Gleam (language) and Erlang/OTP runtime — required to build and run this project.
- Packages (from `gleam.toml`): `gleam_stdlib`, `gleam_otp`, `gleam_erlang`, `gleam_time`, `prng` (dev: `gleeunit`).
- Key source modules:
  - `src/reddit_engine/engine.gleam` — main engine actor and handlers
  - `src/reddit_engine/types.gleam` — core types used by the engine
  - `src/client/api.gleam` — client API used by simulator and clients
  - `src/tester/simulator.gleam` — simulator logic (Zipf helpers, connection cycles)
  - `src/tester/run_simulator.gleam` — runner used to start configured runs
  - `dev/erlang/reddit_client.erl` — Erlang-side stubbed externals (scaffolding for Part II HTTP integration)

Notes:

- The project currently uses in-repo Erlang stubs for externals; for Part 2(live Reddit API) we are considering adding `gleam_httpc` or `gleam_hackney` as BEAM HTTP clients and a JSON library where needed.

### Engine Actor

The engine is a single actor process that maintains:

- User registry
- Sub-reddit registry
- Posts and comments
- Direct messages
- Karma tracking

All operations are handled via message passing. The engine receives `EngineMessage` and responds with `EngineResponse`.

### Client API

The client API provides a synchronous interface for clients to interact with the engine:

- `register_user()` - Register a new user
- `create_subreddit()` - Create a sub-reddit
- `join_subreddit()` - Join a sub-reddit
- `create_post()` - Create a post (supports reposts)
- `create_comment()` - Create a comment (hierarchical)
- `vote_post()` / `vote_comment()` - Upvote or downvote
- `get_feed()` - Get personalized feed
- `send_message()` / `reply_to_message()` - Direct messaging
- `get_messages()` - Retrieve messages

### Zipf Distribution

The simulator uses Zipf distribution to model real-world patterns:

- **Sub-reddit Membership**: Popular sub-reddits (lower rank) have exponentially more members
- **Post Distribution**: Popular sub-reddits receive more posts
- **Formula**: P(rank) = 1/(rank^s), where s is the Zipf parameter

### Connection/Disconnection Simulation

The simulator models real client behavior with connection/disconnection cycles:

- Users spawn as independent client processes
- Each user cycles through connection and disconnection periods
- During connection periods, users perform random activities:
  - Fetch feed (view posts from subscribed subreddits)
  - Check direct messages
  - Send new direct messages
  - Vote on posts
- 2-3 connection cycles per simulated user
- Activities are performed concurrently by multiple client processes

## Performance Metrics

The simulator collects and reports:

- Total operations performed
- Users, sub-reddits, posts, comments created
- Votes cast
- Elapsed time
- Operations per second

## Testing

Run the test suite (if available):

```bash
gleam test
```

## Performance Report

After running the simulator, update `performance_report.md` with your results. The template includes sections for:

- Test configuration
- Operations metrics (posts, comments, votes, messages)
- Timing metrics (elapsed time, ops/sec)
- Distribution analysis (Zipf verification)
- Connection patterns (connection cycles, concurrent activities)

**To generate a report:**

1. Run the simulator: `gleam run -m tester`
2. Copy the metrics from the console output
3. Fill in `performance_report.md` with the actual values

Latest results: we added `performance_metric.md` to the repository which contains the most recent simulator run (parameters, raw output, parsed metrics and notes). See `performance_metric.md` for the 1,000-user run and interpretation notes.

#

Below are screenshots captured during the latest simulator run. Click each thumbnail to view the full-size image in the `images/` folder.

[![Simulation metric 1](images/metric1.png)](images/metric1.png)

[![Simulation metric 2](images/metric2.png)](images/metric2.png)

## Implementation Notes

1. **Actor Model**: Uses Gleam's `gleam/otp/actor` for actor-based concurrency
2. **Message Passing**: All client-engine communication uses synchronous `process.call` with timeouts
3. **State Management**: Engine maintains all state in a single actor process (no shared memory)
4. **Concurrency**: Multiple client processes spawn concurrently for user registration and activities
5. **Zipf Distribution**: Popular subreddits (lower rank) get exponentially more members and posts
6. **Reposts**: 10% of posts are reposts, referencing original post IDs
7. **Connection Cycles**: Users simulate real-world behavior with connect/disconnect patterns
8. **Error Handling**: All operations return `Result` types for proper error handling

## Report

Use the simulator to produce performance reports and save them in the repository (for example, `performance_metric.md`). A recommended workflow:

1. Build the project: `gleam build`
2. Edit `src/tester/run_simulator.gleam` to set the simulation parameters you want (num_users, num_subreddits, posts_per_subreddit, zipf_parameter).
3. Run the simulator runner: `gleam run -m tester/run_simulator`.
4. Copy the console metrics into `performance_metric.md` or enable a JSON/CSV export (future enhancement).

Implemented features (checked off as completed):

- Register account
- Create & join sub-reddit; leave sub-reddit
- Post in sub-reddit (simple text posts)
- Comment in sub-reddit (hierarchical comments)
- Upvote/downvote + compute Karma
- Get feed of posts
- Get list of direct messages; Reply to direct messages
- Implement a tester/simulator
- Simulate many users (configurable, supports thousands)
- Simulate periods of live connection and disconnection
- Simulate Zipf distribution on sub-reddit members
- Increase posts for popular sub-reddits
- Include reposts (10% of posts)
- Separate client and engine processes
- Measure and report performance metrics

## Part 2: REST API Implementation

This project now includes a REST API server and command-line client.

### Running the REST API Server

```bash
gleam run -m rest_api/main
```

The server will start on port 8080 by default.

### Running the CLI Client

In a separate terminal:

```bash
gleam run -m cli_client/main
```

### REST API Endpoints

All endpoints are prefixed with `/api/v1/`:

**Users:**
- `POST /api/v1/users/register` - Register a new user (body: `{"username": "...", "public_key": "..."}`)
- `GET /api/v1/users/{user_id}` - Get user information
- `GET /api/v1/users/{user_id}/feed?limit=10` - Get user feed
- `GET /api/v1/users/{user_id}/messages` - Get user messages
- `GET /api/v1/users/{user_id}/public_key` - Get user's public key (bonus)

**Subreddits:**
- `POST /api/v1/subreddits/create` - Create a subreddit (body: `{"user_id": "...", "name": "..."}`)
- `GET /api/v1/subreddits/{subreddit_id}` - Get subreddit information
- `POST /api/v1/subreddits/join` - Join a subreddit (body: `{"user_id": "...", "subreddit_id": "..."}`)
- `POST /api/v1/subreddits/leave` - Leave a subreddit (body: `{"user_id": "...", "subreddit_id": "..."}`)

**Posts:**
- `POST /api/v1/posts/create` - Create a post (body: `{"user_id": "...", "subreddit_id": "...", "title": "...", "content": "...", "signature": "..."}`)
- `GET /api/v1/posts/{post_id}` - Get post information
- `POST /api/v1/posts/vote` - Vote on a post (body: `{"user_id": "...", "post_id": "...", "vote_type": "upvote"|"downvote"}`)

**Comments:**
- `POST /api/v1/comments/create` - Create a comment (body: `{"user_id": "...", "post_id": "...", "content": "...", "parent_comment_id": "..."}`)
- `POST /api/v1/comments/vote` - Vote on a comment (body: `{"user_id": "...", "comment_id": "...", "vote_type": "upvote"|"downvote"}`)

**Messages:**
- `POST /api/v1/messages/send` - Send a message (body: `{"from": "...", "to": "...", "content": "..."}`)
- `POST /api/v1/messages/reply` - Reply to a message (body: `{"user_id": "...", "message_id": "...", "content": "..."}`)

### CLI Client Commands

- `register <username> [public_key]` - Register a new user
- `user <user_id>` - Get user information
- `create-subreddit <user_id> <name>` - Create a subreddit
- `join-subreddit <user_id> <subreddit_id>` - Join a subreddit
- `leave-subreddit <user_id> <subreddit_id>` - Leave a subreddit
- `create-post <user_id> <subreddit_id> <title> <content> [signature]` - Create a post
- `vote-post <user_id> <post_id> <upvote|downvote>` - Vote on a post
- `create-comment <user_id> <post_id> <content>` - Create a comment
- `feed <user_id> [limit]` - Get user feed
- `send-message <from_user_id> <to_user_id> <content>` - Send a message
- `messages <user_id>` - Get user messages
- `help` - Show help message
- `exit` - Exit the client

### Bonus: Digital Signatures

The implementation includes digital signature support for posts:

1. **User Registration with Public Key**: Users can provide a public key (RSA-2048 or EC-256) during registration
2. **Post Signing**: Posts can include a digital signature computed using the user's private key
3. **Signature Verification**: The server can verify post signatures using the author's public key
4. **Public Key Retrieval**: Users can retrieve other users' public keys via the API

**Note**: In a production system, private keys should never be sent to the server. Signatures should be computed client-side using the user's private key.

## Future Enhancements

Possible improvements:

- Persistence layer (database integration)
- WebSocket support for real-time updates
- Distributed engine (multiple engine processes)
- Load balancing
- Caching layer
- More sophisticated feed algorithms

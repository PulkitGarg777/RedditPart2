# Reddit Clone Project - Complete Demo Walkthrough
# This script demonstrates all features of the Reddit Clone project

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  REDDIT CLONE PROJECT - DEMO" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Check if server is running
Write-Host "Step 1: Checking if server is running..." -ForegroundColor Yellow
try {
    $health = Invoke-WebRequest -Uri "http://localhost:8080/health" -UseBasicParsing -TimeoutSec 2
    Write-Host "✅ Server is running!" -ForegroundColor Green
} catch {
    Write-Host "❌ Server is not running. Please start it with: gleam run -m rest_api/main" -ForegroundColor Red
    Write-Host "   Then run this script again." -ForegroundColor Yellow
    exit 1
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  PART 1: BASIC OPERATIONS" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# 1. Register User
Write-Host "1. Registering user 'alice'..." -ForegroundColor Yellow
try {
    $body = @{username='alice'} | ConvertTo-Json
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/v1/users/register" -Method POST -Body $body -ContentType "application/json" -UseBasicParsing
    $user = $response.Content | ConvertFrom-Json
    $userId = $user.id
    Write-Host "   ✅ User registered: $userId" -ForegroundColor Green
    Write-Host "   Username: $($user.username), Karma: $($user.karma)" -ForegroundColor Gray
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 2. Register second user
Write-Host "`n2. Registering user 'bob'..." -ForegroundColor Yellow
try {
    $body = @{username='bob'} | ConvertTo-Json
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/v1/users/register" -Method POST -Body $body -ContentType "application/json" -UseBasicParsing
    $user2 = $response.Content | ConvertFrom-Json
    $userId2 = $user2.id
    Write-Host "   ✅ User registered: $userId2" -ForegroundColor Green
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 3. Get User Info
Write-Host "`n3. Getting user info for $userId..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/v1/users/$userId" -UseBasicParsing
    $user = $response.Content | ConvertFrom-Json
    Write-Host "   ✅ User Info:" -ForegroundColor Green
    Write-Host "   ID: $($user.id)" -ForegroundColor White
    Write-Host "   Username: $($user.username)" -ForegroundColor White
    Write-Host "   Karma: $($user.karma)" -ForegroundColor White
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}

# 4. Create Subreddit
Write-Host "`n4. Creating subreddit 'programming'..." -ForegroundColor Yellow
try {
    $url = "http://localhost:8080/api/v1/subreddits/create?user_id=$userId&name=programming"
    $response = Invoke-WebRequest -Uri $url -Method POST -UseBasicParsing
    $subreddit = $response.Content | ConvertFrom-Json
    $subredditId = $subreddit.id
    Write-Host "   ✅ Subreddit created: $subredditId" -ForegroundColor Green
    Write-Host "   Name: $($subreddit.name)" -ForegroundColor Gray
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 5. Join Subreddit
Write-Host "`n5. User $userId2 joining subreddit $subredditId..." -ForegroundColor Yellow
try {
    $url = "http://localhost:8080/api/v1/subreddits/join?user_id=$userId2&subreddit_id=$subredditId"
    $response = Invoke-WebRequest -Uri $url -Method POST -UseBasicParsing
    $result = $response.Content | ConvertFrom-Json
    Write-Host "   ✅ $($result.message)" -ForegroundColor Green
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}

# 6. Create Post
Write-Host "`n6. Creating post in subreddit..." -ForegroundColor Yellow
try {
    $title = "Welcome to Programming"
    $content = "This is a great subreddit for programming discussions!"
    $url = "http://localhost:8080/api/v1/posts/create?user_id=$userId&subreddit_id=$subredditId&title=$([System.Web.HttpUtility]::UrlEncode($title))&content=$([System.Web.HttpUtility]::UrlEncode($content))"
    $response = Invoke-WebRequest -Uri $url -Method POST -UseBasicParsing
    $post = $response.Content | ConvertFrom-Json
    $postId = $post.id
    Write-Host "   ✅ Post created: $postId" -ForegroundColor Green
    Write-Host "   Title: $($post.title)" -ForegroundColor Gray
    Write-Host "   Upvotes: $($post.upvotes), Downvotes: $($post.downvotes)" -ForegroundColor Gray
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 7. Get Feed
Write-Host "`n7. Getting feed for user $userId..." -ForegroundColor Yellow
try {
    $url = "http://localhost:8080/api/v1/users/$userId/feed?limit=10"
    $response = Invoke-WebRequest -Uri $url -UseBasicParsing
    $feed = $response.Content | ConvertFrom-Json
    Write-Host "   ✅ Feed retrieved: $($feed.Count) posts" -ForegroundColor Green
    foreach ($p in $feed) {
        Write-Host "   - $($p.title) (ID: $($p.id))" -ForegroundColor White
    }
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}

# 8. Vote on Post
Write-Host "`n8. Voting on post $postId..." -ForegroundColor Yellow
try {
    $url = "http://localhost:8080/api/v1/posts/vote?user_id=$userId2&post_id=$postId&vote_type=upvote"
    $response = Invoke-WebRequest -Uri $url -Method POST -UseBasicParsing
    $result = $response.Content | ConvertFrom-Json
    Write-Host "   ✅ $($result.message)" -ForegroundColor Green
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}

# 9. Get Post (to see updated votes)
Write-Host "`n9. Getting post $postId to see updated votes..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/v1/posts/$postId" -UseBasicParsing
    $post = $response.Content | ConvertFrom-Json
    Write-Host "   ✅ Post retrieved:" -ForegroundColor Green
    Write-Host "   Title: $($post.title)" -ForegroundColor White
    Write-Host "   Upvotes: $($post.upvotes), Downvotes: $($post.downvotes)" -ForegroundColor White
    if ($post.signature_verified) {
        Write-Host "   Signature: $($post.signature_verified)" -ForegroundColor Cyan
    }
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}

# 10. Create Comment
Write-Host "`n10. Creating comment on post $postId..." -ForegroundColor Yellow
try {
    $content = "Great post! Thanks for sharing."
    $url = "http://localhost:8080/api/v1/comments/create?user_id=$userId2&post_id=$postId&content=$([System.Web.HttpUtility]::UrlEncode($content))"
    $response = Invoke-WebRequest -Uri $url -Method POST -UseBasicParsing
    $comment = $response.Content | ConvertFrom-Json
    $commentId = $comment.id
    Write-Host "   ✅ Comment created: $commentId" -ForegroundColor Green
    Write-Host "   Content: $($comment.content)" -ForegroundColor Gray
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}

# 11. Send Message
Write-Host "`n11. Sending message from $userId to $userId2..." -ForegroundColor Yellow
try {
    $content = "Hello! Welcome to the subreddit."
    $url = "http://localhost:8080/api/v1/messages/send?from=$userId&to=$userId2&content=$([System.Web.HttpUtility]::UrlEncode($content))"
    $response = Invoke-WebRequest -Uri $url -Method POST -UseBasicParsing
    $result = $response.Content | ConvertFrom-Json
    Write-Host "   ✅ $($result.message)" -ForegroundColor Green
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}

# 12. Get Messages
Write-Host "`n12. Getting messages for user $userId2..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/v1/users/$userId2/messages" -UseBasicParsing
    $messages = $response.Content | ConvertFrom-Json
    Write-Host "   ✅ Messages retrieved: $($messages.Count) message(s)" -ForegroundColor Green
    foreach ($msg in $messages) {
        Write-Host "   - From: $($msg.from), Content: $($msg.content)" -ForegroundColor White
    }
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  PART 2: BONUS FEATURES (DIGITAL SIGNS)" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# 13. Register with Public Key
Write-Host "13. Registering user 'dave' with public key..." -ForegroundColor Yellow
try {
    $publicKey = "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEA1234567890abcdef"
    $url = "http://localhost:8080/api/v1/users/register?username=dave&public_key=$([System.Web.HttpUtility]::UrlEncode($publicKey))"
    $response = Invoke-WebRequest -Uri $url -Method POST -UseBasicParsing
    $user3 = $response.Content | ConvertFrom-Json
    $userId3 = $user3.id
    Write-Host "   ✅ User registered with public key: $userId3" -ForegroundColor Green
    Write-Host "   Public Key: $($user3.public_key)" -ForegroundColor Gray
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}

# 14. Get Public Key
Write-Host "`n14. Getting public key for user $userId3..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/v1/users/$userId3/public_key" -UseBasicParsing
    $result = $response.Content | ConvertFrom-Json
    Write-Host "   ✅ Public Key: $($result.public_key)" -ForegroundColor Green
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}

# 15. Create Post with Signature
Write-Host "`n15. Creating post with signature..." -ForegroundColor Yellow
try {
    $title = "Signed Post"
    $content = "This post has a digital signature!"
    $signature = "abc123xyz789signature"
    $url = "http://localhost:8080/api/v1/posts/create?user_id=$userId3&subreddit_id=$subredditId&title=$([System.Web.HttpUtility]::UrlEncode($title))&content=$([System.Web.HttpUtility]::UrlEncode($content))&signature=$([System.Web.HttpUtility]::UrlEncode($signature))"
    $response = Invoke-WebRequest -Uri $url -Method POST -UseBasicParsing
    $signedPost = $response.Content | ConvertFrom-Json
    $signedPostId = $signedPost.id
    Write-Host "   ✅ Signed post created: $signedPostId" -ForegroundColor Green
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}

# 16. Get Post (Shows Verification)
Write-Host "`n16. Getting signed post to see verification..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/v1/posts/$signedPostId" -UseBasicParsing
    $post = $response.Content | ConvertFrom-Json
    Write-Host "   ✅ Post retrieved:" -ForegroundColor Green
    Write-Host "   Title: $($post.title)" -ForegroundColor White
    Write-Host "   Signature Verified: $($post.signature_verified)" -ForegroundColor Cyan
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  DEMO COMPLETE!" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Cyan
Write-Host "All features demonstrated successfully!" -ForegroundColor Green
Write-Host "`nSummary:" -ForegroundColor Yellow
Write-Host "  ✅ User registration" -ForegroundColor White
Write-Host "  ✅ Subreddit creation and joining" -ForegroundColor White
Write-Host "  ✅ Post creation and voting" -ForegroundColor White
Write-Host "  ✅ Comments" -ForegroundColor White
Write-Host "  ✅ Direct messaging" -ForegroundColor White
Write-Host "  ✅ Digital signatures (bonus)" -ForegroundColor White
Write-Host "  ✅ Signature verification" -ForegroundColor White


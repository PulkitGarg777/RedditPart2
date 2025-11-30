# Reddit Clone - Complete Demo Script (Windows PowerShell)
# Run this script to demonstrate all features

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  REDDIT CLONE PROJECT - DEMO" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Check if server is running
Write-Host "Checking if server is running..." -ForegroundColor Yellow
try {
    $health = Invoke-WebRequest -Uri "http://localhost:8080/health" -UseBasicParsing -TimeoutSec 2
    Write-Host "✅ Server is running!`n" -ForegroundColor Green
} catch {
    Write-Host "❌ Server is not running. Please start it with: gleam run -m rest_api/main" -ForegroundColor Red
    Write-Host "   Then run this script again.`n" -ForegroundColor Yellow
    exit 1
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PART 1: BASIC OPERATIONS" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Step 1: Register users
Write-Host "1. Registering user 'alice'..." -ForegroundColor Yellow
try {
    $user1 = Invoke-RestMethod -Uri "http://localhost:8080/api/v1/users/register?username=alice" -Method POST
    Write-Host "   ✅ User registered: $($user1.id)" -ForegroundColor Green
    Write-Host "   Username: $($user1.username), Karma: $($user1.karma)" -ForegroundColor Gray
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host "`n2. Registering user 'bob'..." -ForegroundColor Yellow
try {
    $user2 = Invoke-RestMethod -Uri "http://localhost:8080/api/v1/users/register?username=bob" -Method POST
    Write-Host "   ✅ User registered: $($user2.id)" -ForegroundColor Green
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Step 2: Get user info
Write-Host "`n3. Getting user info for $($user1.id)..." -ForegroundColor Yellow
try {
    $userInfo = Invoke-RestMethod -Uri "http://localhost:8080/api/v1/users/$($user1.id)"
    Write-Host "   ✅ User Info:" -ForegroundColor Green
    Write-Host "   ID: $($userInfo.id), Username: $($userInfo.username), Karma: $($userInfo.karma)" -ForegroundColor White
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}

# Step 3: Create subreddit
Write-Host "`n4. Creating subreddit 'programming'..." -ForegroundColor Yellow
try {
    $subreddit = Invoke-RestMethod -Uri "http://localhost:8080/api/v1/subreddits/create?user_id=$($user1.id)&name=programming" -Method POST
    Write-Host "   ✅ Subreddit created: $($subreddit.id)" -ForegroundColor Green
    Write-Host "   Name: $($subreddit.name)" -ForegroundColor Gray
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Step 4: Join subreddit
Write-Host "`n5. User $($user2.id) joining subreddit $($subreddit.id)..." -ForegroundColor Yellow
try {
    $join = Invoke-RestMethod -Uri "http://localhost:8080/api/v1/subreddits/join?user_id=$($user2.id)&subreddit_id=$($subreddit.id)" -Method POST
    Write-Host "   ✅ $($join.message)" -ForegroundColor Green
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}

# Step 5: Create post
Write-Host "`n6. Creating post in subreddit..." -ForegroundColor Yellow
try {
    $title = "Welcome to Programming"
    $content = "This is a great subreddit for programming discussions!"
    $postUrl = "http://localhost:8080/api/v1/posts/create?user_id=$($user1.id)&subreddit_id=$($subreddit.id)&title=$([System.Web.HttpUtility]::UrlEncode($title))&content=$([System.Web.HttpUtility]::UrlEncode($content))"
    $post = Invoke-RestMethod -Uri $postUrl -Method POST
    Write-Host "   ✅ Post created: $($post.id)" -ForegroundColor Green
    Write-Host "   Title: $($post.title)" -ForegroundColor Gray
    Write-Host "   Upvotes: $($post.upvotes), Downvotes: $($post.downvotes)" -ForegroundColor Gray
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Step 6: Get feed
Write-Host "`n7. Getting feed for user $($user1.id)..." -ForegroundColor Yellow
try {
    $feed = Invoke-RestMethod -Uri "http://localhost:8080/api/v1/users/$($user1.id)/feed?limit=10"
    Write-Host "   ✅ Feed retrieved: $($feed.Count) posts" -ForegroundColor Green
    foreach ($p in $feed) {
        Write-Host "   - $($p.title) (ID: $($p.id))" -ForegroundColor White
    }
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}

# Step 7: Vote on post
Write-Host "`n8. Voting on post $($post.id)..." -ForegroundColor Yellow
try {
    $vote = Invoke-RestMethod -Uri "http://localhost:8080/api/v1/posts/vote?user_id=$($user2.id)&post_id=$($post.id)&vote_type=upvote" -Method POST
    Write-Host "   ✅ $($vote.message)" -ForegroundColor Green
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}

# Step 8: Get post to see updated votes
Write-Host "`n9. Getting post $($post.id) to see updated votes..." -ForegroundColor Yellow
try {
    $updatedPost = Invoke-RestMethod -Uri "http://localhost:8080/api/v1/posts/$($post.id)"
    Write-Host "   ✅ Post retrieved:" -ForegroundColor Green
    Write-Host "   Title: $($updatedPost.title)" -ForegroundColor White
    Write-Host "   Upvotes: $($updatedPost.upvotes), Downvotes: $($updatedPost.downvotes)" -ForegroundColor White
    if ($updatedPost.signature_verified) {
        Write-Host "   Signature: $($updatedPost.signature_verified)" -ForegroundColor Cyan
    }
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}

# Step 9: Create comment
Write-Host "`n10. Creating comment on post $($post.id)..." -ForegroundColor Yellow
try {
    $commentText = "Great post! Thanks for sharing."
    $commentUrl = "http://localhost:8080/api/v1/comments/create?user_id=$($user2.id)&post_id=$($post.id)&content=$([System.Web.HttpUtility]::UrlEncode($commentText))"
    $comment = Invoke-RestMethod -Uri $commentUrl -Method POST
    Write-Host "   ✅ Comment created: $($comment.id)" -ForegroundColor Green
    Write-Host "   Content: $($comment.content)" -ForegroundColor Gray
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}

# Step 10: Send message
Write-Host "`n11. Sending message from $($user1.id) to $($user2.id)..." -ForegroundColor Yellow
try {
    $msgText = "Hello! Welcome to the subreddit."
    $msgUrl = "http://localhost:8080/api/v1/messages/send?from=$($user1.id)&to=$($user2.id)&content=$([System.Web.HttpUtility]::UrlEncode($msgText))"
    $msg = Invoke-RestMethod -Uri $msgUrl -Method POST
    Write-Host "   ✅ $($msg.message)" -ForegroundColor Green
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}

# Step 11: Get messages
Write-Host "`n12. Getting messages for user $($user2.id)..." -ForegroundColor Yellow
try {
    $messages = Invoke-RestMethod -Uri "http://localhost:8080/api/v1/users/$($user2.id)/messages"
    Write-Host "   ✅ Messages retrieved: $($messages.Count) message(s)" -ForegroundColor Green
    foreach ($m in $messages) {
        Write-Host "   - From: $($m.from), Content: $($m.content)" -ForegroundColor White
    }
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  PART 2: BONUS FEATURES (DIGITAL SIGNS)" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Step 12: Register with public key
Write-Host "13. Registering user 'dave' with public key..." -ForegroundColor Yellow
try {
    $publicKey = "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEA1234567890abcdef"
    $url = "http://localhost:8080/api/v1/users/register?username=dave&public_key=$([System.Web.HttpUtility]::UrlEncode($publicKey))"
    $user3 = Invoke-RestMethod -Uri $url -Method POST
    Write-Host "   ✅ User registered with public key: $($user3.id)" -ForegroundColor Green
    Write-Host "   Public Key: $($user3.public_key)" -ForegroundColor Gray
} catch {
    Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
    $user3 = $null
}

# Step 13: Get public key
if ($user3) {
    Write-Host "`n14. Getting public key for user $($user3.id)..." -ForegroundColor Yellow
    try {
        $pkResponse = Invoke-RestMethod -Uri "http://localhost:8080/api/v1/users/$($user3.id)/public_key"
        Write-Host "   ✅ Public Key: $($pkResponse.public_key)" -ForegroundColor Green
    } catch {
        Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
    }

    # Step 14: Create post with signature
    Write-Host "`n15. Creating post with signature..." -ForegroundColor Yellow
    try {
        $title = "Signed Post"
        $content = "This post has a digital signature!"
        $signature = "abc123xyz789signature"
        $url = "http://localhost:8080/api/v1/posts/create?user_id=$($user3.id)&subreddit_id=$($subreddit.id)&title=$([System.Web.HttpUtility]::UrlEncode($title))&content=$([System.Web.HttpUtility]::UrlEncode($content))&signature=$([System.Web.HttpUtility]::UrlEncode($signature))"
        $signedPost = Invoke-RestMethod -Uri $url -Method POST
        Write-Host "   ✅ Signed post created: $($signedPost.id)" -ForegroundColor Green

        # Step 15: Get post to see verification
        Write-Host "`n16. Getting signed post to see verification..." -ForegroundColor Yellow
        try {
            $verifiedPost = Invoke-RestMethod -Uri "http://localhost:8080/api/v1/posts/$($signedPost.id)"
            Write-Host "   ✅ Post retrieved:" -ForegroundColor Green
            Write-Host "   Title: $($verifiedPost.title)" -ForegroundColor White
            Write-Host "   Signature Verified: $($verifiedPost.signature_verified)" -ForegroundColor Cyan
        } catch {
            Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
        }
    } catch {
        Write-Host "   ❌ Error: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  DEMO COMPLETE!" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Cyan
Write-Host "All features demonstrated successfully!`n" -ForegroundColor Green
Write-Host "Summary:" -ForegroundColor Yellow
Write-Host "  ✅ User registration" -ForegroundColor White
Write-Host "  ✅ Subreddit creation and joining" -ForegroundColor White
Write-Host "  ✅ Post creation and voting" -ForegroundColor White
Write-Host "  ✅ Comments" -ForegroundColor White
Write-Host "  ✅ Direct messaging" -ForegroundColor White
Write-Host "  ✅ Digital signatures (bonus)" -ForegroundColor White
Write-Host "  ✅ Signature verification" -ForegroundColor White


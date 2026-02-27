<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // This simulates fetching a high score passed down from your Spring Controller via Model/ModelAndView
    // e.g., model.addAttribute("personalBest", 1500);
    Integer personalBest = (Integer) request.getAttribute("personalBest");
    if (personalBest == null) {
        personalBest = 0; // Default if no score is passed
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SceneZone | Terminal Runner</title>
    <style>
        body {
            margin: 0;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            background-color: #0f172a;
            color: #38bdf8;
            font-family: 'Courier New', Courier, monospace;
            overflow: hidden;
        }
        #gameContainer {
            text-align: center;
        }
        canvas {
            background-color: #1e293b;
            border: 2px solid #38bdf8;
            border-radius: 8px;
            box-shadow: 0 0 20px rgba(56, 189, 248, 0.1);
            display: block;
            margin: 0 auto;
        }
        .stats {
            display: flex;
            justify-content: space-between;
            width: 600px;
            margin: 0 auto 15px auto;
            font-size: 1.2rem;
            font-weight: bold;
            letter-spacing: 2px;
        }
        .high-score {
            color: #10b981; /* Neon green for high score */
        }
        p {
            color: #94a3b8;
            font-size: 0.9rem;
            margin-top: 15px;
        }
    </style>
</head>
<body>

    <div id="gameContainer">
        <div class="stats">
            <div class="high-score">HI: <%= personalBest %></div>
            <div>SCORE: <span id="score">0</span></div>
        </div>

        <canvas id="gameCanvas" width="600" height="200"></canvas>
        <p>Press SPACE or Click to jump.</p>
    </div>

    <script>
        const canvas = document.getElementById('gameCanvas');
        const ctx = canvas.getContext('2d');
        const scoreElement = document.getElementById('score');

        // Game State
        let score = 0;
        let gameSpeed = 5;
        let isGameOver = false;
        let animationId;

        // Player Entity
        const player = {
            x: 50,
            y: 150,
            width: 20,
            height: 40,
            dy: 0,
            jumpForce: 10,
            gravity: 0.6,
            grounded: false
        };

        // Obstacles Array
        let obstacles = [];
        let spawnTimer = 0;

        function drawPlayer() {
            ctx.fillStyle = '#38bdf8';
            ctx.fillRect(player.x, player.y, player.width, player.height);
        }

        function updatePlayer() {
            player.y += player.dy;

            if (player.y + player.height < canvas.height) {
                player.dy += player.gravity;
                player.grounded = false;
            } else {
                player.dy = 0;
                player.grounded = true;
                player.y = canvas.height - player.height;
            }
        }

        function jump() {
            if (player.grounded) {
                player.dy = -player.jumpForce;
            }
        }

        function handleObstacles() {
            spawnTimer--;

            if (spawnTimer <= 0) {
                const height = 20 + Math.random() * 25;
                obstacles.push({
                    x: canvas.width,
                    y: canvas.height - height,
                    width: 15,
                    height: height
                });
                spawnTimer = 50 + Math.random() * 50;
            }

            for (let i = 0; i < obstacles.length; i++) {
                let obs = obstacles[i];
                obs.x -= gameSpeed;

                ctx.fillStyle = '#f43f5e';
                ctx.fillRect(obs.x, obs.y, obs.width, obs.height);

                if (
                    player.x < obs.x + obs.width &&
                    player.x + player.width > obs.x &&
                    player.y < obs.y + obs.height &&
                    player.y + player.height > obs.y
                ) {
                    isGameOver = true;
                }
            }

            obstacles = obstacles.filter(obs => obs.x + obs.width > 0);
        }

        function resetGame() {
            obstacles = [];
            score = 0;
            gameSpeed = 5;
            isGameOver = false;
            player.y = canvas.height - player.height;
            player.dy = 0;
            gameLoop();
        }

        function gameLoop() {
            if (isGameOver) {
                ctx.fillStyle = 'rgba(15, 23, 42, 0.7)';
                ctx.fillRect(0, 0, canvas.width, canvas.height);
                ctx.fillStyle = '#f8fafc';
                ctx.font = 'bold 28px Courier New';
                ctx.fillText('SYSTEM FAILURE', canvas.width / 2 - 115, canvas.height / 2);
                ctx.font = '16px Courier New';
                ctx.fillText('Press SPACE to reboot', canvas.width / 2 - 105, canvas.height / 2 + 35);

                // Note: This is where you would send an AJAX POST request to Spring
                // to save the final score if it beats the personal best!

                return;
            }

            ctx.clearRect(0, 0, canvas.width, canvas.height);

            updatePlayer();
            drawPlayer();
            handleObstacles();

            score++;
            if (score % 200 === 0) gameSpeed += 0.5;

            // Display actual score (slowed down slightly for readability)
            scoreElement.innerText = Math.floor(score / 10);

            animationId = requestAnimationFrame(gameLoop);
        }

        window.addEventListener('keydown', (e) => {
            if (e.code === 'Space') {
                if (isGameOver) resetGame();
                else jump();
            }
        });

        canvas.addEventListener('mousedown', () => {
            if (isGameOver) resetGame();
            else jump();
        });

        gameLoop();
    </script>
</body>
</html>
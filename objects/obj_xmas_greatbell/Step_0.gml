event_inherited();
image_index = 0;
swing *= 0.985;
if (obj_game.state == "clear" && !rung) { rung = true; ring(); }
if (rung && obj_game.frame mod 80 == 0 && obj_game.state == "clear") xmas_firework(x + random_range(-200, 200), y - random_range(180, 320), true);

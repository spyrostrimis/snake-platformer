// His bite: the first frames of it hurt this PC's snakes just in front of his face.
if (floor(image_index) == 4) chomp_t++; else chomp_t = 0;
if (obj_game.state == "play" && chomp_t > 0 && chomp_t <= 8)
{
    var _me = id;
    with (obj_player) if (!remote && !hidden && invuln == 0 && sign(x - _me.x) == _me.facing && abs(x - _me.x) < 64 && abs(y - (_me.y - 4)) < 36) _me.bite_snake(id);
}
// Online, the joiner's creatures copy the host's instead of thinking.
if (net_mirror()) { mirror_step(); exit; }
event_inherited();
if (obj_game.state != "play" || !active) exit;

var _angry = hp <= hp_max / 2;   // faster in the second half of the fight
timer--;
if (bite_cd > 0) bite_cd--;
switch (state)
{
    case "walk":
        var _dist = face_player();
        vx = facing * (_angry ? 1.8 : 1.2);
        image_index = (obj_game.frame div 10) mod 2;
        // A snake right in front of his face: he bites.
        var _bp = instance_nearest(x, y, obj_player);
        if (bite_cd == 0 && _bp != noone && !_bp.hidden && sign(_bp.x - x) == facing && abs(_bp.x - x) < 84 && abs(_bp.y - y) < 40)
        {
            state = "bite";
            timer = 34;
            bite_cd = _angry ? 50 : 80;
            break;
        }
        if (timer <= 0)
        {
            // (No throwing at a snake out by the end of the level: the cheese would fly off it.)
            if (_dist > 140 && irandom(1) == 0 && cheese_lands_inside()) { state = "throw"; timer = 24; throws = _angry ? 4 : 3; }
            else { state = "windup"; timer = _angry ? 28 : 40; }
        }
        break;

    case "windup":
        // Shakes on the spot, glove pulled back: a clear warning before the charge.
        vx = 0;
        image_index = 2;
        x += irandom_range(-1, 1);
        if (timer <= 0) { state = "charge"; timer = 70; obj_game.play_sfx(obj_game.sfx.charge); }
        break;

    case "charge":
        vx = facing * (_angry ? 7 : 5.8);
        image_index = 2;
        if ((x <= arena_x1 && facing < 0) || (x >= arena_x2 && facing > 0))
        {
            // The edge of his ground, with no wall there: he skids to a stop and turns round.
            state = "walk";
            timer = 40;
            vx = 0;
            facing = -facing;
            part_particles_create(obj_game.ps, x, y + hh, obj_game.pt_dust, 6);
        }
        else if (hit_wall != 0)
        {
            // Bonk! Dizzy for a moment: the best time to strike.
            state = "dizzy";
            timer = 70;
            vx = 0;
            obj_game.play_sfx(obj_game.sfx.smash);
            part_particles_create(obj_game.ps, x + facing * hw, y, obj_game.pt_rock, 8);
        }
        else if (timer <= 0) { state = "walk"; timer = 80; }
        break;

    case "bite":
        // A quick wind-up (shuffling), then a lunge with his jaws wide open.
        if (timer > 16) { vx = 0; image_index = 0; x += irandom_range(-1, 1); }
        else if (timer > 6) { vx = facing * 4; image_index = 4; }
        else { vx = 0; image_index = 4; }
        if (timer <= 0) { state = "walk"; timer = 50; }
        break;

    case "dizzy":
        vx = 0;
        image_index = 3;
        if (timer <= 0) { state = "walk"; timer = 60; }
        break;

    case "throw":
        vx = 0;
        face_player();
        image_index = 2;
        // The snake moved out by the end of the level: the rest of the cheese stays in his hands.
        if (timer <= 0 && !cheese_lands_inside()) { state = "walk"; timer = 40; }
        else if (timer <= 0)
        {
            shoot(spr_cheese, x + facing * 20, y - 30, cheese_vx(), -7, 0.32);
            obj_game.play_sfx(obj_game.sfx.throw_);
            throws--;
            timer = 22;
            if (throws <= 0) { state = "walk"; timer = 90; }
        }
        else if (timer > 12) image_index = 0;
        break;
}

vy = min(vy + gravity_pull, 9);
entity_move();

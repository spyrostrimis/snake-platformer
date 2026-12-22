var _g = obj_game;
if (!ready)
{
    // Her floor (worked out the same on both PCs).
    ready = true;
    var _ty = floor(y / TILE);
    while (_ty < _g.lvl_h && !is_blocking(grid_type(floor(x / TILE), _ty))) _ty++;
    ground_y = _ty * TILE;
}
if (active && !told && _g.state == "play")
{
    told = true;
    _g.say_here("NOTHING HURTS HER... BUT SHE CAN'T RESIST A MOSQUITO!", 200);
}
// Online, the joiner's creatures copy the host's instead of thinking.
if (net_mirror()) { mirror_step(); exit; }
event_inherited();
if (_g.state != "play") exit;
if (!active) { image_index = 0; exit; }
var _angry = hp <= hp_max / 2;
timer--;

// Mosquitoes keep buzzing in (up to three at a time), close to a snake, on its far side from
// her: near enough that they spot it and follow it at once (lead them to her!).
if (--fly_cd <= 0)
{
    fly_cd = _angry ? 110 : 150;
    var _near = instance_nearest(x, y, obj_player);
    if (instance_number(obj_mosquito) < 3 && _near != noone && !_near.hidden)
    {
        var _side = (_near.x >= x) ? 1 : -1;
        var _mx = _near.x + _side * 180;
        if (_mx > arena_x2 + 40 || _mx < arena_x1 - 40) _mx = _near.x - _side * 180;   // no room past it: on her side
        _mx = clamp(_mx, arena_x1 - 40, arena_x2 + 40);
        var _m = instance_create_layer(_mx, min(_near.y, ground_y - 40) - 110, "Instances", obj_mosquito);
        _m.net_id = _g.net_next_id++;
        _m.follows = true;
        _g.play_sfx(_g.sfx.buzz);
    }
}

var _p = instance_nearest(x, y, obj_player);
if (_p != noone && (_p.hidden || !snake_in_arena(_p))) _p = noone;

// Hit: she croaks, cross, and goes for the snakes again at once.
if (hp < last_hp)
{
    last_hp = hp;
    // No reeling: she crouches straight into her next jump (in mid-leap, she just lands).
    if (state != "jump") { state = "crouch"; timer = 16; }
    snack = noone;
    _g.play_sfx(_g.sfx.croak);
}

// A mosquito close by: she forgets all about the snakes and licks it up.
if (state == "sit" || state == "crouch" || state == "land")
{
    var _m = instance_nearest(x, mouth_y(), obj_mosquito);
    if (_m != noone && point_distance(x, mouth_y(), _m.x, _m.y) < 260)
    {
        state = "lick";
        timer = 100;
        snack = _m;
        facing = sign(_m.x - x + 0.1);
        _g.play_sfx(_g.sfx.tongue);
    }
}

switch (state)
{
    case "sit":
        image_index = 0;
        vx = 0;
        if (_p != noone) facing = sign(_p.x - x + 0.1);
        if (timer <= 0 && _p != noone) { state = "crouch"; timer = _angry ? 14 : 22; }
        break;
    case "crouch":
        image_index = 1;
        vx = 0;
        if (timer <= 0)
        {
            // A great leap, to land right on the snake.
            state = "jump";
            var _tx = (_p != noone) ? _p.x : x;
            facing = sign(_tx - x + 0.1);
            vy = -10.5;
            vx = clamp((_tx - x) / 47, -5.5, 5.5);
            _g.play_sfx(_g.sfx.spring);
        }
        break;
    case "jump":
        image_index = 2;
        if (on_ground && vy >= 0)
        {
            state = "land";
            timer = 20;
            vx = 0;
            _g.shake(14);
            _g.play_sfx(_g.sfx.smash);
            _g.burst(x - 50, y + hh, make_colour_rgb(120, 110, 90), 8);
            _g.burst(x + 50, y + hh, make_colour_rgb(120, 110, 90), 8);
        }
        break;
    case "land":
        image_index = 3;
        if (timer <= 0) { state = "sit"; timer = _angry ? 30 : 55; }
        break;
    case "lick":
        // Her tongue shoots out to the mosquito (it's caught 20 frames in); then she chews,
        // mouth open, for a while.
        image_index = 4;
        vx = 0;
        if (instance_exists(snack)) facing = sign(snack.x - x + 0.1);
        if (timer == 80 && instance_exists(snack) && point_distance(x, mouth_y(), snack.x, snack.y) < 300) with (snack) eaten();
        if (timer <= 0) { state = "sit"; timer = 40; snack = noone; }
        break;
    case "hurt":
        image_index = 5;
        vx = 0;
        if (timer <= 0) { state = "crouch"; timer = 16; }
        break;
}
vy = min(vy + gravity_pull, 11);
entity_move();

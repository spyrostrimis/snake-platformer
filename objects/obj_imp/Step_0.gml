// The first imp a snake of this PC meets: how they work (once a game).
if (!variable_global_exists("imp_told") && obj_game.state == "play")
{
    var _near = false;
    with (obj_player) if (!remote && !hidden && point_distance(x, y, other.x, other.y) < 260) _near = true;
    if (_near) { global.imp_told = true; obj_game.say_here("AN IMP! TURN TO FACE IT AND IT FADES AWAY", 200); }
}
// Online, the joiner's creatures copy the host's instead of thinking.
if (net_mirror()) { mirror_step(); exit; }
event_inherited();
image_speed = 0;
var _g = obj_game;
if (_g.state != "play") exit;
t += 0.08;
if (spit_cd > 0) spit_cd--;
var _p = instance_nearest(x, y, obj_player);
if (_p == noone || _p.hidden || point_distance(x, y, _p.x, _p.y) > 700) { image_index = (_g.frame div 12) mod 2; exit; }
facing = (_p.x >= x) ? 1 : -1;
// Does the snake face it? Then it's shy: it hides its eyes and fades away, still.
var _faced = (_p.facing == sign(x - _p.x)) || abs(x - _p.x) < 4;
if (_faced && spit_t == 0)
{
    image_index = 3;
    y += sin(t) * 0.3;
    exit;
}
if (spit_t > 0)
{
    // Casting: a fireball at the snake.
    spit_t--;
    image_index = 2;
    if (spit_t == 0)
    {
        var _a = point_direction(x, y, _p.x, _p.y);
        var _h = instance_create_layer(x + facing * 14, y - 2, "Instances", obj_hazard);
        _h.sprite_index = spr_fireball;
        _h.vx = lengthdir_x(3.6, _a);
        _h.vy = lengthdir_y(3.6, _a);
        _h.grav = 0;
        _h.spin = true;
        _h.life = 160;
        _h.net_id = _g.net_next_id++;
        _g.play_sfx(_g.sfx.throw_);
        spit_cd = 120;
    }
    exit;
}
// Its back is turned: creep up on it (and close enough, spit fire).
image_index = (_g.frame div 10) mod 2;
var _d = point_distance(x, y, _p.x, _p.y - 10);
if (_d > 30)
{
    x += lengthdir_x(1.3, point_direction(x, y, _p.x, _p.y - 10));
    y += lengthdir_y(1.3, point_direction(x, y, _p.x, _p.y - 10)) + sin(t) * 0.5;
}
if (_d < 150 && spit_cd == 0) spit_t = 18;

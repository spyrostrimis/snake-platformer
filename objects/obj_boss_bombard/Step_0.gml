// How high the view rises for the fight: the deck and the shore both in sight.
if (!ready)
{
    ready = true;
    cam_lock_y = max(0, shore_y + 60 - 450);    // (the view is 800 x 450 for this fight)
}
// Online, the joiner's creatures copy the host's instead of thinking.
if (net_mirror()) { mirror_step(); exit; }
event_inherited();
var _g = obj_game;
if (_g.state != "play") exit;
if (!active) { image_index = 0; exit; }
var _angry = hp <= hp_max / 2;
timer--;

// Every hit: it rocks and smokes for a moment.
if (hp < last_hp)
{
    last_hp = hp;     // (no reeling: it keeps on with what it was doing)
    _g.play_sfx(_g.sfx.growl);
}

var _p = instance_nearest(x, y, obj_player);
switch (state)
{
    case "idle":
        image_index = 0;
        // It only fires at a snake on its beach (or up on the deck).
        if (timer <= 0 && _p != noone && snake_in_arena(_p)) { state = "fire"; timer = 16; shots = _angry ? 2 : 1; }
        break;

    case "fire":
        // A flash and a boom: a bomb lobbed at the snake (the second one leads it a little).
        image_index = (timer > 8) ? 0 : 1;
        if (timer <= 0)
        {
            // A snake up on the deck: it turns its fire on the deck, bombs lobbed all round the
            // snake (they blow up where they land).
            var _dk = noone;
            with (obj_player) if (!hidden && abs(y - (other.y + other.hh - 12)) < 24 && abs(x - other.x) < 260) _dk = id;
            if (_dk != noone)
            {
                for (var _s = -1; _s <= 1; _s++) fire_bomb(clamp(_dk.x + _s * 56 + irandom_range(-10, 10), x - 230, x + 230), 30 + abs(_s) * 6, y + hh - 6);
                shots = 0;
            }
            else if (_p != noone)
            {
                var _lead = (shots == 1 && _angry) ? _p.vx * 40 : 0;
                fire_bomb(_p.x + _lead + irandom_range(-24, 24), _angry ? 62 : 74);
            }
            shots--;
            if (shots > 0) { timer = 24; }
            else { state = "idle"; timer = (_dk != noone) ? (_angry ? 45 : 60) : (_angry ? 80 : 115); }
        }
        break;

    case "hurt":
        image_index = 2;
        if (timer <= 0) { state = "idle"; timer = 50; }
        break;
}

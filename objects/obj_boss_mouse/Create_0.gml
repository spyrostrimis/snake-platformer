/// Big Cheese: a burly boxer mouse in a cheese-wedge helmet.
/// He marches at you, winds up a charge, gets dizzy if he hits the wall, and lobs cheese.
/// Get close in front of him and he bites (CHOMP!), and a red dash straight at his face gets
/// caught in his teeth: a bitten snake can't dash for a while. Hit him from behind, from above,
/// or while he's charging or dizzy.
/// Frames: walking (two), charging / throwing, dizzy, biting.
event_inherited();
boss_name = "BIG CHEESE";
hw = 22;
hh = 26;
hp_max = 12;
hp = hp_max;
attack_states = ["windup", "charge", "bite", "throw"];   // special moves: they hurt even in its safe time
points = 5000;
state = "walk";
timer = 90;
throws = 0;
bite_cd = 60;
chomp_t = 0;            // (every PC) frames he's shown biting: the first few bite

/// The speed across of a cheese lobbed at the nearest snake (straight ahead if there's none).
cheese_vx = function()
{
    var _target = instance_nearest(x, y, obj_player);
    var _d = (_target != noone) ? _target.x - x : facing * 200;
    return clamp(_d / 45, -5, 5);
};

/// True if a cheese thrown now lands inside the level: one that would fly past its edge (a
/// snake out by the door at the end of the level) isn't thrown.
cheese_lands_inside = function()
{
    var _vx = cheese_vx();
    var _cx = x + facing * 20;
    var _cy = y - 30;
    var _cvy = -7;
    // Its arc (as obj_hazard moves it), down to the floor he stands on.
    for (var _k = 0; _k < 200 && _cy + 6 < y + hh; _k++)
    {
        _cvy += 0.32;
        _cx += _vx;
        _cy += _cvy;
    }
    return _cx > 12 && _cx < obj_game.lvl_w * TILE - 12;
};

/// Bites snake _p (a snake of this PC): it's hurt, and its tail too sore to dash for a while.
/// (A tail shield that covers it turns the bite away: no hurt, no sore tail.)
bite_snake = function(_p)
{
    var _g = obj_game;
    if (_p.invuln > 0) return;
    var _hurt = false;
    with (_p)
    {
        _hurt = take_hit(sign(x - other.x), other.id);
        if (_hurt) bitten_t = 360;
    }
    if (!_hurt) return;
    _g.play_sfx(_g.sfx.bonk);
    _g.burst(_p.x, _p.y, c_white, 8);
    if (_p.skin.boost == "dash") _g.say("CHOMP! YOUR TAIL'S TOO SORE TO DASH NOW", 160, _p.stats);
    else _g.say("CHOMP!", 90, _p.stats);
};

/// A snake's tail shield turned him away: a charge bonks off it (dizzy, as off a wall, the time
/// to strike), and a bite is cut short.
on_parried = function()
{
    if (obj_game.net_mode == "client") return;
    if (state == "charge")
    {
        state = "dizzy";
        timer = 70;
        vx = 0;
        obj_game.play_sfx(obj_game.sfx.smash);
        obj_game.shake(4);
    }
    else if (state == "bite") { state = "walk"; timer = 40; bite_cd = 60; vx = 0; }
};

/// Facing a snake, in his guard (walking, throwing, biting), he catches a red dash at his face
/// in his teeth: no damage, and the snake is bitten. (Uses only what online play shares.)
base_kill = kill;
kill = function(_dmg = 1, _by = noone)
{
    var _f = floor(image_index);
    if (instance_exists(_by) && _by.object_index == obj_player && _by.boost_t > 0 && _by.skin.boost == "dash"
        && sign(_by.x - x) == facing && (_f == 0 || _f == 1 || _f == 4) && hurt_t == 0)
    {
        bite_snake(_by);
        if (obj_game.net_mode != "client") { state = "bite"; timer = 14; vx = 0; }
        return;
    }
    base_kill(_dmg, _by);
};

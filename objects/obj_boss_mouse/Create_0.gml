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
hp_max = 8;
hp = hp_max;
attack_states = ["windup", "charge", "bite", "throw"];   // special moves: they hurt even in its safe time
points = 5000;
state = "walk";
timer = 90;
throws = 0;
bite_cd = 60;
chomp_t = 0;            // (every PC) frames he's shown biting: the first few bite

/// Bites snake _p (a snake of this PC): it's hurt, and its tail too sore to dash for a while.
bite_snake = function(_p)
{
    var _g = obj_game;
    if (_p.invuln > 0) return;
    with (_p)
    {
        take_hit(sign(x - other.x));
        bitten_t = 360;
    }
    _g.play_sfx(_g.sfx.bonk);
    _g.burst(_p.x, _p.y, c_white, 8);
    if (_p.skin.boost == "dash") _g.say("CHOMP! YOUR TAIL'S TOO SORE TO DASH NOW", 160, _p.stats);
    else _g.say("CHOMP!", 90, _p.stats);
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

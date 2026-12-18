/// Parent of every creature. Children (obj_bug, obj_bee) call event_inherited() first,
/// then set their own size and movement.
hw = 12;
hh = 12;
vx = 0;
vy = 0;
facing = -1;
on_ground = false;
hit_wall = 0;
hit_ceiling = false;
drop_through = false;
points = 200;
no_gem = false;         // true: leaves no gem behind (the wasp hive's endless wasps)
image_speed = 0.15;
net_id = -1;            // online: the same number on both PCs (its index in the level plan)
net_seen = 0;           // joiner: the last world update that had it
net_tx = x;             // joiner: where the host says it is
net_ty = y;

/// Online, on the joiner's PC: creatures don't think, they glide to where the host's are.
mirror_step = function()
{
    image_speed = 0;
    x = lerp(x, net_tx, 0.4);
    y = lerp(y, net_ty, 0.4);
};

/// Skeletons: only a boost (or the SNUG-ATTACK) breaks them. The tongue and stomps just clank
/// off their bones (a stomp bounces the snake off without hurting it).
boost_only = false;
stomp_breaks = false;   // a stomp breaks it even while it's armoured (the oyster's shell)
clank_t = -100;
clank = function()
{
    var _g = obj_game;
    if (_g.frame - clank_t < 14) return;
    clank_t = _g.frame;
    _g.play_sfx(_g.sfx.clank);
    _g.burst(x, y - 6, c_white, 4);
};

/// True while it can't touch or be touched (a little mole under the ground). Only uses what
/// online play shares (image_index), so both PCs agree.
is_harmless = function() { return false; };

/// True while it bristles with spikes (the swamp snail): then a stomp, a boost or the tongue
/// hurts the snake instead. Only uses image_index, so both PCs agree.
spiky_now = function() { return false; };

/// How many hits it takes. Most creatures go down with one; a tougher one sets more. There's
/// no safe time between hits (that's for bosses): a snake can keep bouncing on its head until
/// it's out.
hits = 1;

/// Knocked out by the tongue, a boost or a stomp of snake _by: a puff of stars, points for
/// that snake and a gem left behind. (A tougher one just takes the hit, until its last.)
kill = function(_dmg = 1, _by = noone)
{
    var _g = obj_game;
    hits -= _dmg;
    if (hits > 0)
    {
        _g.burst(x, y, make_colour_rgb(255, 230, 90), 6);
        _g.play_sfx(_g.sfx.boss_hit);
        // Online, the host keeps count too: the joiner's hits go to it.
        if (_g.net_mode == "client") _g.net_event({ t: "hit", i: net_id, d: _dmg });
        return;
    }
    _g.burst(x, y, make_colour_rgb(255, 230, 90), 16);
    _g.play_sfx(_g.sfx.pop);
    if (_g.net_mode == "client")
    {
        // Online, the host keeps the score; here it goes at once.
        _g.add_popup(x, y - 20, string(points));
        _g.net_event({ t: "hit", i: net_id, d: _dmg });
        // The host's next world updates may still list it: don't bring it back.
        _g.net_gone[$ string(net_id)] = true;
        instance_destroy();
        return;
    }
    _g.add_score(points, x, y - 20, stats_of(_by));
    if (!no_gem && irandom(1) == 0) _g.net_spawned(instance_create_layer(x, y, "Instances", obj_gem), "gem");
    if (_g.net_mode == "host") _g.net_event({ t: "kill", i: net_id });
    instance_destroy();
};

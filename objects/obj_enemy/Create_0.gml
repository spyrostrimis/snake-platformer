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

// Parried by a snake's tail shield: knocked back, easing off (see parry_knock_step, run by
// obj_game's End Step, after every creature's own moves, so walking on can't undo it).
knock_v = 0;            // pixels a step it's being knocked along (0: not knocked)
knock_t = 0;            // steps of knock-back left
knock_last_x = x;       // where the knock-back left it last step
reflect_last = "";      // the parry whose reflected projectile last hit it (see obj_hazard's reflect_strike)

/// Its attack was turned away by a snake's tail shield (bosses with a charge or a bite stop it).
on_parried = function() {};

/// Knocked back towards side _dir (-1 or 1) off a parry: a creature hops back and turns away
/// (so it doesn't walk straight back in), a boss only gives a little.
parry_knock = function(_dir)
{
    if (knock_t > 0) return;
    var _boss = object_is_ancestor(object_index, obj_boss);
    knock_v = _dir * (_boss ? 3 : 6);
    knock_t = 14;
    knock_last_x = x;
    on_parried();
    if (_boss) return;
    facing = _dir;
    if (on_ground) vy = -3;
};

/// One step of the knock-back. While it lasts the creature can't come on towards the snake
/// (its own step towards it is undone), so a charge can't run on through the shield. Creatures
/// that sit around a spot of their own (a bee's base_x, a home_x, an anchor_x) have that spot
/// moved too, so they don't snap back. A boss stays in its arena.
parry_knock_step = function()
{
    knock_t--;
    if (sign(x - knock_last_x) == -sign(knock_v)) x = knock_last_x;
    var _nx = x + knock_v;
    if (!is_blocking(tile_at(_nx + sign(knock_v) * hw, y)))
    {
        x = _nx;
        if (variable_instance_exists(id, "base_x")) base_x += knock_v;
        if (variable_instance_exists(id, "home_x")) home_x += knock_v;
        if (variable_instance_exists(id, "anchor_x")) anchor_x += knock_v;
    }
    else knock_t = 0;
    if (object_is_ancestor(object_index, obj_boss)) x = clamp(x, arena_x1, arena_x2);
    knock_last_x = x;
    knock_v *= 0.8;
    if (knock_t <= 0) { knock_t = 0; knock_v = 0; }
};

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

/// True if snake _p is in its trigger zone (trigger, [x1, y1, x2, y2]: only creatures that have
/// one, from the room's obj_zone_trigger), or within _more pixels of it.
near_trigger = function(_p, _more = 0)
{
    return _p.x > trigger[0] - _more && _p.x < trigger[2] + _more && _p.y > trigger[1] - _more && _p.y < trigger[3] + _more;
};

/// True while touching it is safe, though it can still be hit (a calm ember flower). Only uses
/// image_index, so both PCs agree.
gentle = function() { return false; };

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

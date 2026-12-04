/// A spring pad: lands you very high. squash counts down after a bounce.
/// A perched spring (the volcano's co-op ledge) sits up on a high ledge: a snake that reaches
/// it kicks it off the edge, and where it lands it's a big spring (power 19, ~12 tiles up) for
/// the snake still down below.
image_speed = 0;
squash = 0;
if (!variable_instance_exists(id, "perched")) perched = false;
spring_power = 15;          // how hard it throws a snake up (vy)
dropped = false;            // kicked off its ledge (and landed: a big spring now)
falling = false;
fall_vx = 0;
fall_vy = 0;

/// Kicked off the ledge towards side _dir (here, or by the other PC's snake: _send false).
kick = function(_dir, _send)
{
    if (!perched || falling) return;
    var _g = obj_game;
    perched = false;
    falling = true;
    fall_vx = _dir * 1.5;
    fall_vy = -3;
    _g.play_sfx(_g.sfx.bonk);
    if (_send && _g.net_mode != "") _g.net_event({ t: "kick", d: _dir });
};

/// The present in the secret place. Sir Meltsalot guards it: it opens only once he is beaten.
image_speed = 0;
locked = true;
opened = false;
open_t = 0;
hint_t = 0;

/// Snake _by opens it. (Online, on both PCs: _by is undefined on the joiner's.)
open_up = function(_by)
{
    if (opened) return;
    var _g = obj_game;
    locked = false;
    opened = true;
    _g.shake(10);
    if (!is_undefined(_by)) _g.add_score(10000, x, y - 110, _by.stats);
    for (var _i = -2; _i <= 2; _i++) xmas_firework(x + _i * 40, y - 90 - abs(_i) * 12, _i != 0);
    var _px = x, _py = y, _who = is_undefined(_by) ? noone : _by;
    with (obj_xmas_ctrl) finale(_px, _py, _who);
    xmas_net_tell({ t: "xfin" });
};

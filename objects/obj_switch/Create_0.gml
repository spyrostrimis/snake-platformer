/// A lever that opens the gates (obj_gate), and drops the level's switch logs if it has any
/// (L.switch_logs: a way up for the other snake). A snake pulls it by touching it or with its
/// tongue; the partner (one player) pulls it too. Online, a pull on either PC does it on both.
image_speed = 0;
image_index = 0;
pulled = false;

/// Pulled: the lever flips, the gates open. _send: tell the other PC (online).
pull = function(_send)
{
    if (pulled) return;
    var _g = obj_game;
    pulled = true;
    image_index = 1;
    _g.play_sfx(_g.sfx.flag);
    _g.burst(x, y - 30, make_colour_rgb(120, 255, 120), 10);
    with (obj_gate) open_gate();
    _g.drop_switch_logs();
    if (_send && _g.net_mode != "") _g.net_event({ t: "switch" });
};

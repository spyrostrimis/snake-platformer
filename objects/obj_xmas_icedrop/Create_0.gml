/// An icicle hanging from a ledge: it shivers when a snake comes under it, then drops. Another
/// one grows after a while.
image_speed = 0;
/// It starts to shiver. (Online the host says when, and drops it.)
shiver = function()
{
    t = 1;
    if (xmas_near(x, y, 500)) obj_game.play_sfx(obj_game.sfx.rattle);
    xmas_net_tell({ t: "xice", i: net_id });
};
t = 0;                  // over 0: shivering; under 0: growing back

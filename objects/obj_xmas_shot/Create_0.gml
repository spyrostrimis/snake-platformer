/// A cannon's snowball. It makes a wyvern drop its ornament... unless the wyvern bats it back with its tail:
/// then it flies at a snake, who can parry it in turn. (vx, vy and by, the snake that fired it,
/// are set when it's made.)
hostile = false;
judged = [];            // the wyverns that made up their mind about it
size = 1.5;
life = 400;
if (!variable_instance_exists(id, "xid")) xid = obj_game.net_next_id++;     // online: the same number on both PCs
net_tx = x;             // online, joiner: where the host's is
net_ty = y;
sent_t = 0;             // online, joiner: steps until it can touch this snake again (just parried)

/// Parried by snake _by: back to the wyverns.
send_back = function(_by)
{
    hostile = false;
    by = _by;
    judged = [];
    vx = -vx;
    vy = -abs(vy) - 1.5;
};

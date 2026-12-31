/// Drives the connection: STUN, relay polling, hole punching, pings and timeouts.
var _now = current_time;

// On a home network, shout for the other game (and to learn our own address there).
if ((state == "stun" || state == "signal" || state == "punch") && _now - broadcast_last >= 1000)
{
    broadcast_last = _now;
    lan_call();
}

switch (state)
{
    case "stun":
        // Ask again every 400 ms; carry on once two servers answered, or after 1.5 s with
        // one answer, or after 4 s with none (then only this PC / the home network work).
        if (_now - stun_last > 400) stun_send();
        var _answers = array_length(stun_ports);
        if (pub_port > 0 && (nat_symmetric || _answers >= 2 || _now - stun_started > 1500)) after_stun();
        else if (_now - stun_started > 4000) after_stun();
        break;

    case "signal":
    case "punch":
        // The relay: the host posts its address once (again if it changes) and checks for
        // a joiner; a joiner checks for the host's address, then posts its own.
        if (direct_ip == "")
        {
            if (role == "host" && _now - published_at > 600000) relay_publish("offer");
            if (role == "join" && offer_found && state == "punch" && answer_count < 4 && _now - published_at > 8000)
            {
                relay_publish("answer");
                answer_count++;
            }
            if (role == "join" && _now - stun_started > 12000) poll_every = max(poll_every, 6000);
            if (_now - poll_last > poll_every) relay_poll();
        }

        // Keep the router's door open, and notice if our public port changes.
        if (_now - stun_refresh > 20000) { stun_refresh = _now; stun_send(); }

        if (state == "punch")
        {
            if (_now - punch_last >= 100)
            {
                punch_last = _now;
                punch_all();
            }
            var _waited = _now - punch_started;
            if (_waited > 8000) detail = "Still trying... (" + string(_waited div 1000) + " s)";
            if (role == "join" && _waited > NET_PUNCH_TIMEOUT)
            {
                state = "failed";
                status = "Couldn't connect.";
                detail = (os_type == os_macosx) ? "Mac: allow this game in System Settings > Privacy & Security > Local Network."
                    : (touch_device() ? "Some mobile networks block direct links. Try with both of you on Wi-Fi."
                    : "A firewall may be blocking the game, or your routers block direct links (CGNAT).");
            }
        }
        else if (role == "join" && offer_found == false && _now - stun_started > 60000)
        {
            state = "failed";
            status = "No room " + code + " found.";
            detail = "Check the code, and that your friend is hosting.";
        }
        break;

    case "connected":
        if (_now - ping_last >= 500)
        {
            ping_last = _now;
            begin_packet(NET_PK.ping);
            buffer_write(out_buf, buffer_f64, _now);
            send_peer();
        }
        if (_now - last_recv > NET_DROP_TIMEOUT)
        {
            state = "lost";
            status = "Connection lost.";
            detail = "Nothing heard from your friend for " + string(NET_DROP_TIMEOUT div 1000) + " seconds.";
        }
        break;
}

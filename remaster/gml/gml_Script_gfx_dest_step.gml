// DEADBOLT: Noir Remaster - per-frame update (oGfxEnv Step_0).
// Watches vanilla state without patching it (verified in decomp/CodeEntries):
//  - pFixture Step_2 (and oLightpost1/oDockLight/oLightfixtureGarage own Step_2): hp <= 0 -> dead++ once.
//    A power cut only sets child.turned_off on the oLightDynamic, never `dead`, so cuts don't fire here.
//  - oDoor1/2/4 Step_2: while opening (open == 0) active goes 1 -> 2 on the frame image_index >= 2 and the
//    oBDoor blocker is destroyed. That frame is the breach. Closing never sets active = 2.
//  - oGlass Step_2 (panes made by oWindowCut): hp <= 0 or touched by pPhys/pNPC -> 8 oPhysGlass + instance_destroy.
//    oWindow1..7 (pWindow) are decorative sprites with no hp and never break.
if (!global.gfx_on)
    exit;
global.gfx_dst_frame++;
var tvfx = global.gfx_vfx;
var tmax = global.gfx_dst_trk_max;
var tvx1 = view_xview[0] - 32;
var tvy1 = view_yview[0] - 32;
var tvx2 = view_xview[0] + view_wview[0] + 32;
var tvy2 = view_yview[0] + view_hview[0] + 32;
var tq, tang, tspd, tn, tsx, tsy, tsgn;
// A. Rescan every 30 frames: .nc levels create their instances after room start
global.gfx_dst_scan_t--;
if (global.gfx_dst_scan_t <= 0)
{
    global.gfx_dst_scan_t = 30;
    with (pFixture)
    {
        // only the children whose Create defines `dead` (oAptChand / oDetector1 excluded)
        if (object_index == oLightfixture1 || object_index == oLightfixture2 || object_index == oLightfixture3 || object_index == oLightfixture4 || object_index == oLightfixture5 || object_index == oLightfixture6 || object_index == oLightfixtureGarage || object_index == oWarehouseLight1 || object_index == oLightpost1 || object_index == oConstructionLight1 || object_index == oConstructionLight2 || object_index == oDockLight || object_index == oLampFloor1 || object_index == oStrobeLight || object_index == oPartySpotlight)
        {
            var tfnew = 1;
            for (var tfk = 0; tfk < global.gfx_dst_fx_n && tfnew; tfk++)
                if (global.gfx_dst_fx_id[tfk] == id)
                    tfnew = 0;
            if (tfnew && global.gfx_dst_fx_n < tmax)
            {
                global.gfx_dst_fx_id[global.gfx_dst_fx_n] = id;
                global.gfx_dst_fx_dead[global.gfx_dst_fx_n] = dead;
                global.gfx_dst_fx_n++;
            }
        }
    }
    // pDoor also parents oCrate1 (no active/open); oDoor3 is the saloon swing door (no active, no breach)
    with (pDoor)
    {
        if (object_index == oDoor1 || object_index == oDoor2 || object_index == oDoor4)
        {
            var tdnew = 1;
            for (var tdk = 0; tdk < global.gfx_dst_dr_n && tdnew; tdk++)
                if (global.gfx_dst_dr_id[tdk] == id)
                    tdnew = 0;
            if (tdnew && global.gfx_dst_dr_n < tmax)
            {
                global.gfx_dst_dr_id[global.gfx_dst_dr_n] = id;
                global.gfx_dst_dr_act[global.gfx_dst_dr_n] = active;
                global.gfx_dst_dr_n++;
            }
        }
    }
    with (oGlass)
    {
        var tgnew = 1;
        for (var tgk = 0; tgk < global.gfx_dst_gl_n && tgnew; tgk++)
            if (global.gfx_dst_gl_id[tgk] == id)
                tgnew = 0;
        if (tgnew && global.gfx_dst_gl_n < tmax)
        {
            global.gfx_dst_gl_id[global.gfx_dst_gl_n] = id;
            global.gfx_dst_gl_x1[global.gfx_dst_gl_n] = bbox_left;
            global.gfx_dst_gl_y1[global.gfx_dst_gl_n] = bbox_top;
            global.gfx_dst_gl_x2[global.gfx_dst_gl_n] = bbox_right;
            global.gfx_dst_gl_y2[global.gfx_dst_gl_n] = bbox_bottom;
            global.gfx_dst_gl_dir[global.gfx_dst_gl_n] = hurt_dir;
            global.gfx_dst_gl_f[global.gfx_dst_gl_n] = hurt_force;
            global.gfx_dst_gl_n++;
        }
    }
}
// B. Shot-out bulbs: spark shower, socket arc, warm flash, falling glass
var tf = 0;
while (tf < global.gfx_dst_fx_n)
{
    var tfid = global.gfx_dst_fx_id[tf];
    if (!instance_exists(tfid))
    {
        global.gfx_dst_fx_n--;
        global.gfx_dst_fx_id[tf] = global.gfx_dst_fx_id[global.gfx_dst_fx_n];
        global.gfx_dst_fx_dead[tf] = global.gfx_dst_fx_dead[global.gfx_dst_fx_n];
    }
    else
    {
        var tdead = tfid.dead;
        if (tdead && !global.gfx_dst_fx_dead[tf] && tvfx)
        {
            // socket = the point vanilla spawns its own oPhysGlass from
            tsx = tfid.x;
            tsy = tfid.bbox_top + 3;
            if (tfid.object_index == oLightpost1)
                tsy = tfid.y - tfid.sprite_height;
            else if (tfid.object_index == oDockLight)
                tsy = tfid.y + tfid.sprite_height;
            for (var tu = 0; tu < 10 && position_meeting(tsx, tsy, pB); tu++)
                tsy += 1;
            tn = irandom_range(14, 18);
            repeat (tn)
            {
                tq = global.gfx_dst_p_i;
                global.gfx_dst_p_i = (tq + 1) mod global.gfx_dst_p_max;
                tang = random_range(200, 340);
                if (random(1) < 0.3)
                    tang = random(360);
                tspd = random_range(1.2, 3.6);
                global.gfx_dst_p_t[tq] = 1;
                global.gfx_dst_p_k[tq] = 0;
                global.gfx_dst_p_x[tq] = tsx + random_range(-2, 2);
                global.gfx_dst_p_y[tq] = tsy + random_range(-1, 2);
                global.gfx_dst_p_vx[tq] = lengthdir_x(tspd, tang);
                global.gfx_dst_p_vy[tq] = lengthdir_y(tspd, tang);
                global.gfx_dst_p_ang[tq] = 0;
                global.gfx_dst_p_va[tq] = 0;
                global.gfx_dst_p_life[tq] = irandom_range(28, 56);
                global.gfx_dst_p_len[tq] = 1;
                global.gfx_dst_p_seed[tq] = random(100);
                global.gfx_dst_p_lw[tq] = -1;
            }
            tn = irandom_range(6, 10);
            repeat (tn)
            {
                tq = global.gfx_dst_p_i;
                global.gfx_dst_p_i = (tq + 1) mod global.gfx_dst_p_max;
                tang = random_range(190, 350);
                tspd = random_range(0.4, 1.8);
                global.gfx_dst_p_t[tq] = 1;
                global.gfx_dst_p_k[tq] = 1;
                global.gfx_dst_p_x[tq] = tsx + random_range(-3, 3);
                global.gfx_dst_p_y[tq] = tsy + random_range(-1, 2);
                global.gfx_dst_p_vx[tq] = lengthdir_x(tspd, tang);
                global.gfx_dst_p_vy[tq] = lengthdir_y(tspd, tang);
                global.gfx_dst_p_ang[tq] = random(360);
                global.gfx_dst_p_va[tq] = random_range(-30, 30);
                global.gfx_dst_p_life[tq] = 400;
                global.gfx_dst_p_len[tq] = random_range(1, 2);
                global.gfx_dst_p_seed[tq] = random(100);
                global.gfx_dst_p_lw[tq] = -1;
            }
            tq = global.gfx_dst_arc_i;
            global.gfx_dst_arc_i = (tq + 1) mod global.gfx_dst_arc_max;
            global.gfx_dst_arc_x[tq] = tsx;
            global.gfx_dst_arc_y[tq] = tsy;
            global.gfx_dst_arc_t[tq] = irandom_range(25, 35);
            // warm pop of light (same transient-light ring gfx_fx_muzzle writes)
            tq = global.gfx_pl_i;
            global.gfx_pl_i = (tq + 1) mod global.gfx_pl_max;
            global.gfx_pl_x[tq] = tsx;
            global.gfx_pl_y[tq] = tsy;
            global.gfx_pl_r[tq] = 58;
            global.gfx_pl_t[tq] = 7;
            global.gfx_pl_tm[tq] = 7;
            global.gfx_pl_c[tq] = make_color_rgb(255, 225, 160);
        }
        global.gfx_dst_fx_dead[tf] = tdead;
        tf++;
    }
}
// C. Door openings: subtle doorway draft dust (away from the opener); wood splinters ONLY on violent blast/bullet hits!
var td = 0;
while (td < global.gfx_dst_dr_n)
{
    var tdid = global.gfx_dst_dr_id[td];
    if (!instance_exists(tdid))
    {
        global.gfx_dst_dr_n--;
        global.gfx_dst_dr_id[td] = global.gfx_dst_dr_id[global.gfx_dst_dr_n];
        global.gfx_dst_dr_act[td] = global.gfx_dst_dr_act[global.gfx_dst_dr_n];
    }
    else
    {
        var tact = tdid.active;
        if (tact == 2 && global.gfx_dst_dr_act[td] != 2 && tdid.open == 0 && tvfx)
        {
            var tdy1 = tdid.bbox_top;
            var tdy2 = tdid.bbox_bottom;
            var tdmy = (tdy1 + tdy2) * 0.5;
            tsx = tdid.x;
            tsgn = sign(tdid.image_xscale);
            if (tsgn == 0)
                tsgn = 1;
            var tnp = instance_nearest(tsx, tdy2 - 16, pNPC);
            if (tnp != noone && instance_exists(tnp))
            {
                if (abs(tnp.x - tsx) > 1)
                    tsgn = sign(tsx - tnp.x);
                else if (abs(tnp.hsp) > 0.1)
                    tsgn = sign(tnp.hsp);
            }
            // Regular door opens: just 1-2 soft doorway draft dust puffs, zero violent splinter bursts
            var tdust = make_color_rgb(150, 140, 124);
            tn = irandom_range(1, 2);
            repeat (tn)
            {
                gfx_fx_smoke(tsx + (tsgn * random_range(1, 4)), random_range(tdy1 + 6, tdy2 - 4), tsgn * random_range(0.15, 0.45), random_range(-0.18, 0.04), random_range(3, 5.5), irandom_range(26, 44));
                tq = (global.gfx_smk_i + global.gfx_smk_max - 1) mod global.gfx_smk_max;
                global.gfx_smk_c[tq] = merge_colour(tdust, global.gfx_smk_c[tq], 0.35);
            }
            // Wood splinters ONLY if a bullet or explosion is actually striking right at this doorway
            var tviol = 0;
            var tvdir = 90 - (90 * tsgn);
            with (oExplosion)
            {
                if (!tviol && point_distance(x, y, tsx, tdmy) < 64)
                {
                    tviol = 1;
                    tvdir = point_direction(x, y, tsx, tdmy);
                }
            }
            if (!tviol)
            {
                with (oBullet1)
                {
                    if (!tviol && point_distance(x, y, tsx, tdmy) < 36)
                    {
                        tviol = 1;
                        tvdir = point_direction(xprevious, yprevious, x, y);
                    }
                }
            }
            if (tviol)
            {
                tn = irandom_range(4, 7);
                repeat (tn)
                {
                    tq = global.gfx_dst_p_i;
                    global.gfx_dst_p_i = (tq + 1) mod global.gfx_dst_p_max;
                    tang = tvdir + random_range(-32, 32);
                    tspd = random_range(1.4, 3.4);
                    global.gfx_dst_p_t[tq] = 1;
                    global.gfx_dst_p_k[tq] = 2;
                    global.gfx_dst_p_x[tq] = tsx + lengthdir_x(2, tvdir);
                    global.gfx_dst_p_y[tq] = random_range(tdy1 + 6, tdy2 - 6);
                    global.gfx_dst_p_vx[tq] = lengthdir_x(tspd, tang);
                    global.gfx_dst_p_vy[tq] = lengthdir_y(tspd, tang) - random(0.9);
                    global.gfx_dst_p_ang[tq] = random(360);
                    global.gfx_dst_p_va[tq] = random_range(-24, 24);
                    global.gfx_dst_p_life[tq] = 400;
                    global.gfx_dst_p_len[tq] = random_range(2, 4.5);
                    global.gfx_dst_p_seed[tq] = random(100);
                    global.gfx_dst_p_lw[tq] = -1;
                }
            }
        }
        global.gfx_dst_dr_act[td] = tact;
        td++;
    }
}
// D. Window panes: cache bbox + last bullet hit while alive; when one is gone, read actual velocity from vanilla's
// freshly-spawned oPhysGlass shards (oGlass destroys itself in Step_2 before our Step_0 can see the fatal hurt_dir!).
// More than 4 vanishing on one frame is a level unload, not gunfire: drop silently.
var tlost = 0;
for (var tg = 0; tg < global.gfx_dst_gl_n; tg++)
{
    var tgid = global.gfx_dst_gl_id[tg];
    if (instance_exists(tgid))
    {
        global.gfx_dst_gl_dir[tg] = tgid.hurt_dir;
        global.gfx_dst_gl_f[tg] = tgid.hurt_force;
    }
    else
        tlost++;
}
var tgo = (tlost <= 4 && tvfx);
var tgi = 0;
while (tgi < global.gfx_dst_gl_n)
{
    if (instance_exists(global.gfx_dst_gl_id[tgi]))
        tgi++;
    else
    {
        var tgx1 = global.gfx_dst_gl_x1[tgi];
        var tgy1 = global.gfx_dst_gl_y1[tgi];
        var tgx2 = global.gfx_dst_gl_x2[tgi];
        var tgy2 = global.gfx_dst_gl_y2[tgi];
        tsx = (tgx1 + tgx2) / 2;
        var tgmy = (tgy1 + tgy2) / 2;
        if (tgo && tsx > tvx1 && tsx < tvx2 && tgy2 > tvy1 && tgy1 < tvy2)
        {
            var tgdir = global.gfx_dst_gl_dir[tgi];
            var tgotdir = 0;
            // 1. Best source: average velocity of vanilla's freshly-impulsed oPhysGlass shards right at this pane
            var tsvx = 0;
            var tsvy = 0;
            var tscnt = 0;
            with (oPhysGlass)
            {
                if (point_distance(x, y, tsx, tgmy) < 48)
                {
                    tsvx += phy_speed_x;
                    tsvy += phy_speed_y;
                    tscnt++;
                }
            }
            if (tscnt > 0 && ((tsvx * tsvx) + (tsvy * tsvy)) > 0.04)
            {
                tgdir = point_direction(0, 0, tsvx, tsvy);
                tgotdir = 1;
            }
            if (!tgotdir && global.gfx_dst_gl_f[tgi] > 0)
                tgotdir = 1;
            if (!tgotdir)
            {
                // 2. Fallback (character walked/rolled through): push along mover velocity or away from nearest pNPC
                var tgn = instance_nearest(tsx, tgmy, pNPC);
                if (tgn != noone && instance_exists(tgn))
                {
                    if (abs(tgn.hsp) > 0.2 || abs(tgn.vsp) > 0.2)
                        tgdir = point_direction(0, 0, tgn.hsp, tgn.vsp);
                    else if (tgn.x > tsx)
                        tgdir = 180;
                    else
                        tgdir = 0;
                }
                else
                    tgdir = choose(0, 180);
            }
            tn = irandom_range(10, 14);
            repeat (tn)
            {
                tq = global.gfx_dst_p_i;
                global.gfx_dst_p_i = (tq + 1) mod global.gfx_dst_p_max;
                tang = tgdir + random_range(-34, 34);
                tspd = random_range(1.2, 3.8);
                global.gfx_dst_p_t[tq] = 1;
                global.gfx_dst_p_k[tq] = 1;
                global.gfx_dst_p_x[tq] = tsx + random_range(-2, 2);
                global.gfx_dst_p_y[tq] = random_range(tgy1 + 2, tgy2 - 2);
                global.gfx_dst_p_vx[tq] = lengthdir_x(tspd, tang);
                global.gfx_dst_p_vy[tq] = lengthdir_y(tspd, tang) - random(0.8);
                global.gfx_dst_p_ang[tq] = random(360);
                global.gfx_dst_p_va[tq] = random_range(-35, 35);
                global.gfx_dst_p_life[tq] = 400;
                global.gfx_dst_p_len[tq] = random_range(2, 4.2);
                global.gfx_dst_p_seed[tq] = random(100);
                global.gfx_dst_p_lw[tq] = -1;
            }
        }
        global.gfx_dst_gl_n--;
        global.gfx_dst_gl_id[tgi] = global.gfx_dst_gl_id[global.gfx_dst_gl_n];
        global.gfx_dst_gl_x1[tgi] = global.gfx_dst_gl_x1[global.gfx_dst_gl_n];
        global.gfx_dst_gl_y1[tgi] = global.gfx_dst_gl_y1[global.gfx_dst_gl_n];
        global.gfx_dst_gl_x2[tgi] = global.gfx_dst_gl_x2[global.gfx_dst_gl_n];
        global.gfx_dst_gl_y2[tgi] = global.gfx_dst_gl_y2[global.gfx_dst_gl_n];
        global.gfx_dst_gl_dir[tgi] = global.gfx_dst_gl_dir[global.gfx_dst_gl_n];
        global.gfx_dst_gl_f[tgi] = global.gfx_dst_gl_f[global.gfx_dst_gl_n];
    }
}
// E. Particle physics: gravity, wall rebound, floor bounce; glass/wood settle, sparks bounce until they burn out
for (var tp = 0; tp < global.gfx_dst_p_max; tp++)
{
    if (global.gfx_dst_p_t[tp] == 1)
    {
        var tpk = global.gfx_dst_p_k[tp];
        var tpx = global.gfx_dst_p_x[tp];
        var tpy = global.gfx_dst_p_y[tp];
        var tpvx = global.gfx_dst_p_vx[tp];
        var tpvy = global.gfx_dst_p_vy[tp] + 0.2;
        if (tpk == 0)
        {
            tpvy -= 0.05;
            tpvx *= 0.98;
        }
        if (position_meeting(tpx + tpvx, tpy, pB))
            tpvx = -tpvx * 0.4;
        tpx += tpvx;
        tpy += tpvy;
        global.gfx_dst_p_ang[tp] += global.gfx_dst_p_va[tp];
        if (tpvy > 0 && position_meeting(tpx, tpy + 1, pB))
        {
            for (var tpu = 0; tpu < 6 && position_meeting(tpx, tpy, pB); tpu++)
                tpy -= 1;
            if (tpk == 0)
            {
                tpvy = -tpvy * 0.35;
                tpvx *= 0.7;
            }
            else if (tpvy < 1.3)
            {
                global.gfx_dst_p_t[tp] = 2;
                tpvx = 0;
                tpvy = 0;
                global.gfx_dst_p_va[tp] = 0;
                global.gfx_dst_p_ang[tp] = random_range(-10, 10) + (180 * irandom(1));
            }
            else
            {
                tpvy = -tpvy * 0.3;
                tpvx *= 0.55;
                global.gfx_dst_p_va[tp] *= 0.5;
            }
        }
        global.gfx_dst_p_x[tp] = tpx;
        global.gfx_dst_p_y[tp] = tpy;
        global.gfx_dst_p_vx[tp] = tpvx;
        global.gfx_dst_p_vy[tp] = tpvy;
        global.gfx_dst_p_life[tp]--;
        if ((global.gfx_dst_p_life[tp] <= 0 || tpy > (room_height + 32)) && global.gfx_dst_p_t[tp] == 1)
            global.gfx_dst_p_t[tp] = 0;
    }
}
// F. Socket arcs burn down
for (var ta = 0; ta < global.gfx_dst_arc_max; ta++)
    if (global.gfx_dst_arc_t[ta] > 0)
        global.gfx_dst_arc_t[ta]--;

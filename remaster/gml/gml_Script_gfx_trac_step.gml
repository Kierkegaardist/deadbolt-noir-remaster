// DEADBOLT: Noir Remaster - bullet tracers & wall ricochet sparks step (once per frame; oGfxEnv Step_0).
// Vanilla oBullet1 facts this relies on (decomp/CodeEntries):
//   Create_0: damage, sp (px per step, 100), imp_amount, team ("player" / "enemy" / "neither"), pierce, headshot_mult,
//   bullet_refund, damage_list, cover_list, hit, hit_head, trail, will_destroy. No speed / weapon / is_pellet fields:
//   it moves itself by sp along direction in Step_0 (x += lengthdir_x(sp, direction)).
//   fire_bullet: sets pierce, damage, headshot_mult, damage_max, imp_amount, direction, team = the shooter's team, and
//   bumps global.stat_bullets_fired once per bullet when team == "player". fire_shotgun: per pellet sp = 40 + random(10).
//   oSniperPlayer / oSniperEnemy / oPControl make sp = 3, alarm[0] = 1..2 teleport rounds (never traced here).
//   Step_0: collision_line_advanced against pCollision; a pB (wall) hit sets x, y = the wall point, cuts damage by pierce
//   and instance_destroy()s it when round(damage) < 5, all inside the same step. Other_0 (outside room) and Alarm_0 kill it.
// So a bullet's last step is never observed: on death, its last step is re-cast from its last seen position to find
// what stopped it (wall = ricochet). A player shot that dies before it is ever seen shows up as a stat_bullets_fired
// bump with no new bullet, and is re-cast from oP's muzzle tip.
var ts_sh = global.stat_bullets_fired;
if (global.gfx_trac_shot_prev < 0 || ts_sh < global.gfx_trac_shot_prev)
    global.gfx_trac_shot_prev = ts_sh;
var ts_fired = ts_sh - global.gfx_trac_shot_prev;
global.gfx_trac_shot_prev = ts_sh;
if (!global.gfx_on || !global.gfx_vfx)
{
    // off: drop everything, so switching on never resolves stale bullets
    gfx_trac_clear();
    exit;
}
var ts_i, ts_j, ts_n, ts_s, ts_a, ts_x0, ts_y0, ts_nx, ts_ny;
global.gfx_trac_tick++;
var ts_tick = global.gfx_trac_tick;

// ---------- age streaks + flashes, move sparks (before new ones are added, so a fresh one draws its full life) ----------
for (ts_i = 0; ts_i < global.gfx_trac_sg_max; ts_i++)
{
    if (global.gfx_trac_sg_t[ts_i] > 0)
        global.gfx_trac_sg_t[ts_i]--;
}
for (ts_i = 0; ts_i < global.gfx_trac_fl_max; ts_i++)
{
    if (global.gfx_trac_fl_t[ts_i] > 0)
        global.gfx_trac_fl_t[ts_i]--;
}
for (ts_i = 0; ts_i < global.gfx_trac_sp_max; ts_i++)
{
    if (global.gfx_trac_spt[ts_i] > 0)
    {
        global.gfx_trac_spt[ts_i]--;
        global.gfx_trac_spvx[ts_i] *= 0.97;
        global.gfx_trac_spvy[ts_i] += 0.2;
        ts_x0 = global.gfx_trac_spx[ts_i];
        ts_y0 = global.gfx_trac_spy[ts_i];
        ts_nx = ts_x0 + global.gfx_trac_spvx[ts_i];
        if (position_meeting(ts_nx, ts_y0, pB))
        {
            global.gfx_trac_spvx[ts_i] *= -0.4;
            global.gfx_trac_spvy[ts_i] *= 0.85;
            ts_nx = ts_x0;
        }
        ts_ny = ts_y0 + global.gfx_trac_spvy[ts_i];
        if (position_meeting(ts_nx, ts_ny, pB))
        {
            global.gfx_trac_spvy[ts_i] *= -0.4;
            global.gfx_trac_spvx[ts_i] *= 0.8;
            ts_ny = ts_y0;
        }
        global.gfx_trac_spx[ts_i] = ts_nx;
        global.gfx_trac_spy[ts_i] = ts_ny;
    }
}

// ---------- player weapon class + muzzle tip (shoot_default / rotate_arm) ----------
// Suppressed: 6 SUPP 9mm, 19 TACTICAL SMG, 25 SUPP PDW, 31 SUPP SHOTGUN. Heavy: shotguns 2, 13, 22, 30; 15 REVENANT,
// 9 BOLT-ACTION RIFLE. Not bullets: 18 crossbow (bumps the stat by hand), 28 / 33 grenade launchers, 29 lich arm.
var ts_pw = -1;
var ts_pgun = 0;
var ts_px = 0;
var ts_py = 0;
var ts_pa = 0;
with (oP)
{
    if (ts_pw < 0)
    {
        ts_pw = weapon_current;
        if (visible && global.weapon[ts_pw, 3] == 1)
        {
            ts_pgun = 1;
            ts_pa = arm_angle;
            ts_px = x + (arm_xo * image_xscale) + lengthdir_x(arm_l, arm_angle);
            ts_py = y + (arm_yo * image_yscale) + lengthdir_y(arm_l, arm_angle);
        }
    }
}
var ts_pk = 1;
if (ts_pw == 6 || ts_pw == 19 || ts_pw == 25 || ts_pw == 31)
    ts_pk = 0;
else if (ts_pw == 2 || ts_pw == 13 || ts_pw == 22 || ts_pw == 30 || ts_pw == 15 || ts_pw == 9)
    ts_pk = 2;
var ts_plen = 100;
if (ts_pw == 2 || ts_pw == 13 || ts_pw == 22 || ts_pw == 30 || ts_pw == 31)
    ts_plen = 50;

// ---------- track live bullets: one crisp segment per observed step ----------
var ts_new = 0;
var ts_slot, ts_free, ts_k;
with (oBullet1)
{
    if (sp >= 8)
    {
        ts_slot = -1;
        ts_free = -1;
        for (ts_j = 0; ts_j < global.gfx_trac_max && ts_slot < 0; ts_j++)
        {
            if (global.gfx_trac_id[ts_j] == id)
                ts_slot = ts_j;
            else if (ts_free < 0 && global.gfx_trac_id[ts_j] == noone)
                ts_free = ts_j;
        }
        if (ts_slot < 0 && ts_free >= 0)
        {
            ts_slot = ts_free;
            global.gfx_trac_id[ts_slot] = id;
            ts_k = 3;
            if (team == "player")
            {
                ts_new++;
                ts_k = ts_pk;
                // fire_shotgun pellets fly at 40..50
                if (ts_k == 1 && sp < 60)
                    ts_k = 2;
            }
            global.gfx_trac_k[ts_slot] = ts_k;
            ts_x0 = xprevious;
            ts_y0 = yprevious;
        }
        else if (ts_slot >= 0)
        {
            ts_x0 = global.gfx_trac_x[ts_slot];
            ts_y0 = global.gfx_trac_y[ts_slot];
        }
        if (ts_slot >= 0)
        {
            // clamp: a teleport (reflect mask) never draws a streak across the room
            if (point_distance(ts_x0, ts_y0, x, y) > (sp * 1.5) + 8)
            {
                ts_x0 = x - lengthdir_x(sp, direction);
                ts_y0 = y - lengthdir_y(sp, direction);
            }
            if (point_distance(ts_x0, ts_y0, x, y) >= 1)
            {
                ts_j = global.gfx_trac_sg_i;
                global.gfx_trac_sg_i = (ts_j + 1) mod global.gfx_trac_sg_max;
                global.gfx_trac_sg_x1[ts_j] = ts_x0;
                global.gfx_trac_sg_y1[ts_j] = ts_y0;
                global.gfx_trac_sg_x2[ts_j] = x;
                global.gfx_trac_sg_y2[ts_j] = y;
                global.gfx_trac_sg_k[ts_j] = global.gfx_trac_k[ts_slot];
                global.gfx_trac_sg_h[ts_j] = 1;
                global.gfx_trac_sg_tm[ts_j] = 5 - (global.gfx_trac_k[ts_slot] == 0);
                global.gfx_trac_sg_t[ts_j] = global.gfx_trac_sg_tm[ts_j];
            }
            global.gfx_trac_x[ts_slot] = x;
            global.gfx_trac_y[ts_slot] = y;
            global.gfx_trac_d[ts_slot] = direction;
            global.gfx_trac_sp[ts_slot] = sp;
            global.gfx_trac_seen[ts_slot] = ts_tick;
        }
    }
}

// ---------- bullets gone since last step: queue their final step for re-casting ----------
global.gfx_trac_rq_n = 0;
for (ts_i = 0; ts_i < global.gfx_trac_max; ts_i++)
{
    if (global.gfx_trac_id[ts_i] != noone && global.gfx_trac_seen[ts_i] != ts_tick)
    {
        // still alive but slowed under 8 (reflect mask): just stop tracing it
        if (!instance_exists(global.gfx_trac_id[ts_i]) && global.gfx_trac_rq_n < global.gfx_trac_rq_max)
        {
            ts_n = global.gfx_trac_rq_n;
            global.gfx_trac_rq_x[ts_n] = global.gfx_trac_x[ts_i];
            global.gfx_trac_rq_y[ts_n] = global.gfx_trac_y[ts_i];
            global.gfx_trac_rq_d[ts_n] = global.gfx_trac_d[ts_i];
            global.gfx_trac_rq_l[ts_n] = global.gfx_trac_sp[ts_i] + 2;
            global.gfx_trac_rq_k[ts_n] = global.gfx_trac_k[ts_i];
            global.gfx_trac_rq_e[ts_n] = 1;
            global.gfx_trac_rq_n++;
        }
        global.gfx_trac_id[ts_i] = noone;
    }
}
// player shots that died before they were ever seen (point-blank walls): re-cast from the muzzle with the weapon's spread
ts_n = ts_fired - ts_new;
if (ts_n > 0 && ts_pgun && ts_pw != 18 && ts_pw != 28 && ts_pw != 29 && ts_pw != 33 && !instance_exists(oSniperPlayer))
{
    ts_a = global.weapon[ts_pw, 0] / 2;
    repeat (min(ts_n, 12))
    {
        if (global.gfx_trac_rq_n < global.gfx_trac_rq_max)
        {
            ts_j = global.gfx_trac_rq_n;
            global.gfx_trac_rq_x[ts_j] = ts_px;
            global.gfx_trac_rq_y[ts_j] = ts_py;
            global.gfx_trac_rq_d[ts_j] = ts_pa + random_range(-ts_a, ts_a);
            global.gfx_trac_rq_l[ts_j] = ts_plen;
            global.gfx_trac_rq_k[ts_j] = ts_pk;
            global.gfx_trac_rq_e[ts_j] = 0;
            global.gfx_trac_rq_n++;
        }
    }
}

// ---------- resolve: nearest stopper on the ray (wall, prop, fixture, destructible, the round's target team) ----------
var ts_rx, ts_ry, ts_rd, ts_ex, ts_ey, ts_hx, ts_hy, ts_found, ts_wall, ts_o, ts_obj, ts_bx, ts_by, ts_dx, ts_dy;
var ts_vx, ts_vy, ts_nl, ts_dot, ts_ra, ts_na, ts_ox, ts_oy, ts_v;
for (ts_i = 0; ts_i < global.gfx_trac_rq_n; ts_i++)
{
    ts_rx = global.gfx_trac_rq_x[ts_i];
    ts_ry = global.gfx_trac_rq_y[ts_i];
    ts_rd = global.gfx_trac_rq_d[ts_i];
    ts_k = global.gfx_trac_rq_k[ts_i];
    ts_ex = ts_rx + lengthdir_x(global.gfx_trac_rq_l[ts_i], ts_rd);
    ts_ey = ts_ry + lengthdir_y(global.gfx_trac_rq_l[ts_i], ts_rd);
    ts_hx = ts_ex;
    ts_hy = ts_ey;
    ts_found = 0;
    ts_wall = 0;
    for (ts_o = 0; ts_o < 5; ts_o++)
    {
        ts_obj = pB;
        if (ts_o == 1)
            ts_obj = pPhys;
        else if (ts_o == 2)
            ts_obj = pFixture;
        else if (ts_o == 3)
            ts_obj = pDestruct;
        else if (ts_o == 4)
        {
            ts_obj = pEnemy;
            if (ts_k == 3)
                ts_obj = pFriend;
        }
        // only searches up to the nearest stopper found so far; halving as collision_line_advanced does
        if (collision_line(ts_rx, ts_ry, ts_hx, ts_hy, ts_obj, 1, 0) != noone)
        {
            ts_bx = ts_hx;
            ts_by = ts_hy;
            ts_dx = ts_bx - ts_rx;
            ts_dy = ts_by - ts_ry;
            while (abs(ts_dx) >= 1 || abs(ts_dy) >= 1)
            {
                ts_dx /= 2;
                ts_dy /= 2;
                if (collision_line(ts_rx, ts_ry, ts_bx - ts_dx, ts_by - ts_dy, ts_obj, 1, 0) != noone)
                {
                    ts_bx -= ts_dx;
                    ts_by -= ts_dy;
                }
            }
            ts_hx = ts_bx;
            ts_hy = ts_by;
            ts_found = 1;
            ts_wall = (ts_o == 0);
        }
    }
    // final streak: to what stopped it, or off the room edge (Other_0); otherwise it faded out unseen, draw nothing
    if (!ts_found && global.gfx_trac_rq_e[ts_i] && (ts_ex < 0 || ts_ey < 0 || ts_ex > room_width || ts_ey > room_height))
        ts_found = 1;
    if (ts_found && point_distance(ts_rx, ts_ry, ts_hx, ts_hy) >= 1)
    {
        ts_j = global.gfx_trac_sg_i;
        global.gfx_trac_sg_i = (ts_j + 1) mod global.gfx_trac_sg_max;
        global.gfx_trac_sg_x1[ts_j] = ts_rx;
        global.gfx_trac_sg_y1[ts_j] = ts_ry;
        global.gfx_trac_sg_x2[ts_j] = ts_hx;
        global.gfx_trac_sg_y2[ts_j] = ts_hy;
        global.gfx_trac_sg_k[ts_j] = ts_k;
        global.gfx_trac_sg_h[ts_j] = 0;
        global.gfx_trac_sg_tm[ts_j] = 5 - (ts_k == 0);
        global.gfx_trac_sg_t[ts_j] = global.gfx_trac_sg_tm[ts_j];
    }
    if (ts_wall)
    {
        // surface normal from the wall's neighbours: sparks bounce off it, never into it
        ts_nx = 0;
        ts_ny = 0;
        if (position_meeting(ts_hx - 4, ts_hy, pB))
            ts_nx += 1;
        if (position_meeting(ts_hx + 4, ts_hy, pB))
            ts_nx -= 1;
        if (position_meeting(ts_hx, ts_hy - 4, pB))
            ts_ny += 1;
        if (position_meeting(ts_hx, ts_hy + 4, pB))
            ts_ny -= 1;
        ts_vx = lengthdir_x(1, ts_rd);
        ts_vy = lengthdir_y(1, ts_rd);
        ts_nl = sqrt((ts_nx * ts_nx) + (ts_ny * ts_ny));
        if (ts_nl == 0)
        {
            ts_nx = -ts_vx;
            ts_ny = -ts_vy;
        }
        else
        {
            ts_nx /= ts_nl;
            ts_ny /= ts_nl;
        }
        ts_dot = (ts_vx * ts_nx) + (ts_vy * ts_ny);
        ts_ra = point_direction(0, 0, ts_nx, ts_ny);
        if (ts_dot < 0)
            ts_ra = point_direction(0, 0, ts_vx - (2 * ts_dot * ts_nx), ts_vy - (2 * ts_dot * ts_ny));
        ts_na = point_direction(0, 0, ts_nx, ts_ny);
        ts_ox = ts_hx + (ts_nx * 3);
        ts_oy = ts_hy + (ts_ny * 3);
        ts_s = global.gfx_trac_fl_i;
        global.gfx_trac_fl_i = (ts_s + 1) mod global.gfx_trac_fl_max;
        global.gfx_trac_fl_x[ts_s] = ts_hx + ts_nx;
        global.gfx_trac_fl_y[ts_s] = ts_hy + ts_ny;
        global.gfx_trac_fl_t[ts_s] = 2;
        // ponytail: pellets throw 2..4 so a 10-pellet blast stays inside the 48-spark pool
        ts_n = irandom_range(5, 8);
        if (global.gfx_trac_rq_l[ts_i] < 60)
            ts_n = irandom_range(2, 4);
        repeat (ts_n)
        {
            ts_a = ts_ra + random_range(-32, 32);
            if ((lengthdir_x(1, ts_a) * ts_nx) + (lengthdir_y(1, ts_a) * ts_ny) < 0.15)
                ts_a = ts_na + random_range(-60, 60);
            ts_v = random_range(1.8, 4.2);
            ts_s = global.gfx_trac_sp_i;
            global.gfx_trac_sp_i = (ts_s + 1) mod global.gfx_trac_sp_max;
            global.gfx_trac_spx[ts_s] = ts_ox;
            global.gfx_trac_spy[ts_s] = ts_oy;
            global.gfx_trac_spvx[ts_s] = lengthdir_x(ts_v, ts_a);
            global.gfx_trac_spvy[ts_s] = lengthdir_y(ts_v, ts_a) - 0.6;
            global.gfx_trac_sptm[ts_s] = irandom_range(14, 26);
            global.gfx_trac_spt[ts_s] = global.gfx_trac_sptm[ts_s];
        }
    }
}
global.gfx_trac_rq_n = 0;

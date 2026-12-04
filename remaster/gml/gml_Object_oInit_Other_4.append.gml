// DEADBOLT: Noir Remaster Room Start hook (oInit Other_4):
// Ensures persistent oGfxPost exists in every non-logo room, and spawns oGfxEnv in vanilla missions & the Apartment.
if (room != rm_logo)
{
    if (!instance_exists(oGfxPost))
        instance_create(0, 0, oGfxPost);
    if ((room == global.mission_room || room == rm_apt) && !global.gfx_ext_active)
        if (!instance_exists(oGfxEnv))
            instance_create(0, 0, oGfxEnv);
}

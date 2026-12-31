class CfgWeapons {
    class CBA_MiscItem;
    class CBA_MiscItem_ItemInfo;
    class LODESTAR_Tablet: CBA_MiscItem {
        scope = 2;
        scopeArsenal = 2;
        author = "Axion Interactive";
        displayName = "Lodestar Tablet";
        descriptionShort = "Command tablet with Holocom, messages, cameras and reports.";
        picture = UI(item_tablet);
        model = "\x\lodestar\addons\main\model\tablet.p3d";
        ACE_isTool = 1;
        class ItemInfo: CBA_MiscItem_ItemInfo {mass = 12;};
    };
    class LODESTAR_Sensor: LODESTAR_Tablet {
        displayName = "Lodestar Motion Sensor";
        descriptionShort = "Put it down from the Sensors page. Warns the command post when an enemy walks or drives past.";
        picture = UI(item_sensor);
        model = "\x\lodestar\addons\main\model\sensor.p3d";
        class ItemInfo: CBA_MiscItem_ItemInfo {mass = 8;};
    };
    class LODESTAR_Handheld: LODESTAR_Tablet {
        displayName = "Lodestar Wrist Terminal";
        descriptionShort = "Lodestar on your left forearm: map, orders, messages and your squad at a glance, and every other app.";
        picture = UI(item_handheld);
        model = "\x\lodestar\addons\main\model\handheld.p3d";
        class ItemInfo: CBA_MiscItem_ItemInfo {mass = 4;};
    };
};

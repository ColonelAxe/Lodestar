// The levels are the rights somebody has in Lodestar: use it, give orders, or change command posts as Zeus.
format ["LEVEL %1", switch (true) do {
    case (!isNull getAssignedCuratorLogic player): {4};
    case (LODESTAR_ordersByAll || {[player] call LODESTAR_fnc_isLeader}): {3};
    default {2};
}]

pragma Singleton

import QtQuick
import Quickshell

//
// Tastaturnavigation ueber beliebige Layouts.
//
// Statt jede Card von Hand zu verketten, sammelt der Controller alle sichtbaren
// Elemente mit "navFocusable: true" und waehlt bei Richtungstasten das
// geometrisch naechstliegende. Damit bleibt die Navigation korrekt, wenn Karten
// wegen fehlender Hardware ausgeblendet werden.
//
Singleton {
    id: root

    // Wurzel des aktuell sichtbaren Inhalts; wird vom Overlay gesetzt.
    property Item scope: null
    property Item current: null

    signal focusChanged(Item item)

    function collect(item, result) {
        if (!item)
            return result;
        for (let index = 0; index < item.children.length; index++) {
            const child = item.children[index];
            if (!child || child.visible === false)
                continue;
            if (child.navFocusable === true && child.width > 0 && child.height > 0)
                result.push(child);
            collect(child, result);
        }
        return result;
    }

    function candidates() {
        return collect(scope, []);
    }

    function centerOf(item) {
        const point = item.mapToItem(scope, item.width / 2, item.height / 2);
        return { x: point.x, y: point.y };
    }

    function focusItem(item) {
        if (!item)
            return false;
        current = item;
        item.forceActiveFocus();
        focusChanged(item);
        return true;
    }

    // Erstes Element in Lesereihenfolge - beim Oeffnen und Seitenwechsel.
    function focusFirst() {
        const items = candidates();
        if (items.length === 0) {
            current = null;
            return false;
        }
        items.sort((a, b) => {
            const first = centerOf(a);
            const second = centerOf(b);
            return Math.abs(first.y - second.y) > 24 ? first.y - second.y : first.x - second.x;
        });
        return focusItem(items[0]);
    }

    // Richtung: "left" | "right" | "up" | "down"
    function move(direction) {
        const items = candidates();
        if (items.length === 0)
            return false;
        if (!current || items.indexOf(current) === -1)
            return focusFirst();

        const origin = centerOf(current);
        const horizontal = direction === "left" || direction === "right";
        const sign = (direction === "right" || direction === "down") ? 1 : -1;

        let best = null;
        let bestScore = Number.MAX_VALUE;

        for (let index = 0; index < items.length; index++) {
            const item = items[index];
            if (item === current)
                continue;
            const point = centerOf(item);
            const along = horizontal ? (point.x - origin.x) * sign : (point.y - origin.y) * sign;
            const across = horizontal ? Math.abs(point.y - origin.y) : Math.abs(point.x - origin.x);

            if (along <= 1)
                continue;
            // Bewegung in Richtung zaehlt voll, seitlicher Versatz doppelt -
            // so gewinnt der Nachbar in derselben Zeile bzw. Spalte.
            const score = along + across * 2;
            if (score < bestScore) {
                bestScore = score;
                best = item;
            }
        }

        return best ? focusItem(best) : false;
    }

    // Tab / Shift+Tab in Lesereihenfolge, mit Umbruch am Ende.
    function cycle(forward) {
        const items = candidates();
        if (items.length === 0)
            return false;
        items.sort((a, b) => {
            const first = centerOf(a);
            const second = centerOf(b);
            return Math.abs(first.y - second.y) > 24 ? first.y - second.y : first.x - second.x;
        });
        const index = items.indexOf(current);
        if (index === -1)
            return focusItem(items[0]);
        const next = (index + (forward ? 1 : -1) + items.length) % items.length;
        return focusItem(items[next]);
    }

    function reset() {
        current = null;
    }
}

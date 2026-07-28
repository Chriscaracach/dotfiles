"""
Workaround for Chromium/Electron tray icons (Slack, Drata Agent, ...) not
showing in qtile's StatusNotifier widget.

Chromium apps register their StatusNotifierItem at
/org/chromium/StatusNotifierItem/1 (qtile's watcher does capture that path),
but they don't implement D-Bus introspection, so qtile's
StatusNotifierItem.start() finds no interfaces and falls back to a proxy at
the *default* path (/StatusNotifierItem), where nothing exists. Fetching the
icon then raises DBusError and the item is silently dropped.

Fix: when introspection yields nothing, build the fallback proxy from the
hardcoded spec at the path the app actually registered (self.path) instead of
the default one, and verify it responds. Icon fetching is also guarded so a
misbehaving item is skipped instead of crashing the host.

Based on libqtile 0.36.0 statusnotifier.py; delete this file once fixed
upstream (https://github.com/qtile/qtile/issues/3418 is the related issue).
"""

from dbus_fast import InterfaceNotFoundError, InvalidBusNameError, InvalidObjectPathError
from dbus_fast.errors import DBusError
from libqtile.log_utils import logger
from libqtile.widget.helpers.status_notifier import statusnotifier as _sni


async def _patched_start(self):
    found_path = False

    while not found_path:
        try:
            introspection = await self.bus.introspect(self.service, self.path)
            found_path = True
        except InvalidBusNameError:
            return False
        except InvalidObjectPathError:
            logger.info("Cannot find %s path on %s.", self.path, self.service)
            if self.path == _sni.STATUSNOTIFIER_PATH:
                return False
            self.path = _sni.STATUSNOTIFIER_PATH

    try:
        obj = self.bus.get_proxy_object(self.service, self.path, introspection)
    except InvalidBusNameError:
        return False

    interface_found = False
    for interface in _sni.ITEM_INTERFACES:
        try:
            self.item = obj.get_interface(interface)
            interface_found = True
            break
        except InterfaceNotFoundError:
            continue

    if not interface_found:
        # FIX: try the hardcoded spec at the path the app registered
        # (Chromium apps expose the item there but are not introspectable),
        # before falling back to the default path.
        for path in dict.fromkeys((self.path, _sni.STATUSNOTIFIER_PATH)):
            try:
                obj = self.bus.get_proxy_object(
                    self.service, path, _sni.STATUS_NOTIFIER_ITEM_SPEC
                )
                item = obj.get_interface("org.kde.StatusNotifierItem")
                await item.get_id()  # verify the object actually lives here
                self.item = item
                self.path = path
                interface_found = True
                break
            except (InterfaceNotFoundError, DBusError):
                continue
        if not interface_found:
            logger.warning(
                "Failed to find StatusNotifierItem interface on %s.", self.service
            )
            return False

    try:
        await self._get_local_icon(fallback=False)

        if self.icon:
            self.item.on_new_icon(self._update_local_icon)
        else:
            for icon in ["Icon", "Attention", "Overlay"]:
                await self._get_icon(icon)

            if self.has_icons:
                self.item.on_new_icon(self._new_icon)
                self.item.on_new_attention_icon(self._new_attention_icon)
                self.item.on_new_overlay_icon(self._new_overlay_icon)

        if not self.has_icons:
            logger.warning(
                f"Cannot find icon: {self.last_icon_name!r} in current theme "
                "and no icon provided by StatusNotifierItem."
            )
            self.item.on_new_icon(self._update_local_icon)
            await self._get_local_icon()
    except DBusError as e:
        logger.warning("Dropping StatusNotifierItem %s: %s", self.service, e)
        return False

    return True


_sni.StatusNotifierItem.start = _patched_start

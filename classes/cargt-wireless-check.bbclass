# Parse-time checks for the Cargt Wi-Fi/Bluetooth convention. Inherited
# (INHERIT) by conf/machine/include/cargt-wireless.inc, so every Cargt i.MX
# machine runs them once, when the configuration is parsed: a machine that
# breaks the convention fails to parse instead of building an image that
# quietly loses (or half-keeps) its radio.

addhandler cargt_wireless_check
cargt_wireless_check[eventmask] = "bb.event.ConfigParsed"
python cargt_wireless_check() {
    d = e.data
    machine = d.getVar('MACHINE')
    value = d.getVar('CARGT_WIRELESS')
    # Not a Cargt i.MX machine (e.g. another multiconfig in the same build
    # that never included cargt-wireless.inc): nothing to check.
    if value is None:
        return
    if d.getVar('CARGT_WIRELESS_FEATURES_%s' % value) is None:
        bb.fatal('%s: CARGT_WIRELESS = "%s" is not a known radio, see '
                 'conf/machine/include/cargt-wireless.inc' % (machine, value))

    # "none" next to a radio feature means a machine (or product layer) added
    # wifi, bluetooth or a chip flag itself instead of setting CARGT_WIRELESS,
    # e.g. a machine conf that requires the SoC include rather than the SOM
    # include, so CARGT_WIRELESS fell back to "none". Building it would leave
    # a kernel without the 802.11/Bluetooth stacks and no radio services,
    # while still installing the chip's driver and firmware.
    features = (d.getVar('MACHINE_FEATURES') or '').split()
    if 'cargt-no-wireless' in features:
        radio = [f for f in features
                 if f in ('wifi', 'bluetooth', 'morsemicro') or f.startswith('nxp')]
        if radio:
            bb.fatal('%s: CARGT_WIRELESS = "none" (cargt-no-wireless), but MACHINE_FEATURES '
                     'also has "%s". Machines must not add Wi-Fi/Bluetooth features '
                     'themselves: require the SOM include (which sets CARGT_WIRELESS) or set '
                     'CARGT_WIRELESS to the fitted radio, and drop those features. See '
                     'conf/machine/include/cargt-wireless.inc.' % (machine, ' '.join(radio)))
}

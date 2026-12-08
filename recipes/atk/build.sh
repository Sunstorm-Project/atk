PKG_CODE="SSTatk"
# ATK 2.36.0 — last release before ATK was effectively folded into
# GTK 4 (GTK 4 has its own a11y stack and does not consume ATK).
# Pure GLib/GObject library; meson-only build (autotools dropped at 2.27).
# Pairs with GTK+ 2.24.x and Pango 1.42.x already in the stack.
VERSION="2.36.0"
URL="https://download.gnome.org/sources/atk/2.36/atk-${VERSION}.tar.xz"
SHA256="fb76247e369402be23f1f5c65d38a9639c1164d934e40f6a9cf3c9e96b652788"

build_atk() {
    banner "Building: atk ${VERSION}"
    local staging_destination="${STAGING}/atk"
    local source_directory="${WORK}/atk-${VERSION}"
    rm -rf "$staging_destination" "${source_directory}"

    ensure_deps atk

    download "${URL}" "${SOURCES}/atk-${VERSION}.tar.xz"
    verify_sha256 "${SOURCES}/atk-${VERSION}.tar.xz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/atk-${VERSION}.tar.xz"

    # ATK's build calls glib-mkenums (Python script staged by SSTglib
    # under ${SYSROOT}${PREFIX}/bin). Same PATH-prepend pattern as
    # librsvg so the generator resolves at build time.
    PATH="${SYSROOT}${PREFIX}/bin:${PATH}" \
    std_meson_build atk "${source_directory}" "$staging_destination" \
        -Dintrospection=false \
        -Ddocs=false

    # Stage for downstream (gtk+2 needs atk)
    cp -rP "${staging_destination}${PREFIX}/lib"/libatk*.so* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r  "${staging_destination}${PREFIX}/include"/* "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true
    mkdir -p "${SYSROOT}${PREFIX}/lib/pkgconfig"
    cp "${staging_destination}${PREFIX}/lib/pkgconfig"/atk*.pc \
        "${SYSROOT}${PREFIX}/lib/pkgconfig/" 2>/dev/null || true

    pkg_staging "${PKG_CODE}" "${VERSION}" "${staging_destination}" "${PACKAGES_DIR}/atk"
}

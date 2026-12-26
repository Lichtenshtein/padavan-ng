# https://www.torproject.org/download/tor
# https://gitlab.torproject.org/tpo/core/tor
# https://deb.torproject.org/torproject.org/pool/main/t/tor
# https://dist.torproject.org

SRC_VER=0.4.9.18
SRC_NAME=tor-tor-$(SRC_VER)
SRC_URL=https://gitlab.torproject.org/tpo/core/tor/-/archive/tor-$(SRC_VER)/tor-tor-$(SRC_VER).tar.bz2

COPTS := $(if $(CONFIG_CC_OPTIMIZE_FOR_SIZE),-Os,-O2)
EXTRA_FLAGS := -ffunction-sections -fdata-sections -fvisibility=hidden

CFLAGS   := $(COPTS) $(filter-out -O%, $(CFLAGS)) $(EXTRA_FLAGS)
CXXFLAGS := $(COPTS) $(filter-out -O%, $(CXXFLAGS)) $(EXTRA_FLAGS)
LDFLAGS  += -Wl,--gc-sections

THISDIR = $(shell pwd)

all: download_test extract_test config_test
	$(MAKE) -j$(HOST_NCPU) -C $(SRC_NAME)

download_test:
	( if [ ! -f $(SRC_NAME).tar.bz2 ]; then \
		wget -t5 -T20 --no-check-certificate -O $(SRC_NAME).tar.bz2 $(SRC_URL) \
			|| rm -f $(SRC_NAME).tar.bz2; \
	fi )

extract_test:
	( if [ ! -d $(SRC_NAME) ]; then \
		tar xjf $(SRC_NAME).tar.bz2; \
		if [ -d $(THISDIR)/patches ] && [ "$$(ls -A $(THISDIR)/patches/*.patch 2>/dev/null)" ]; then \
			find $(THISDIR)/patches -type f -name "*.patch" -print0 \
			  | sort -z \
			  | xargs -r -t -0 -n 1 patch -d $(SRC_NAME) -p1 -i; \
		fi; \
	fi )

config_test:
	( if [ -f ./config_done ]; then \
		echo "the same configuration"; \
	else \
		$(MAKE) configure && touch config_done; \
	fi )

configure:
	( cd $(SRC_NAME) ; \
	autoreconf -fi ; \
	./configure \
		--prefix=/usr \
		--host=$(HOST_TARGET) \
		--build=$(HOST_BUILD) \
		--sysconfdir=/etc/storage \
		--disable-unittests \
		--disable-android \
		--disable-tool-name-check \
		--disable-gcc-hardening \
		--disable-asciidoc \
		--disable-systemd \
		--disable-lzma \
		--disable-zstd; \
	)

clean:
	if [ -f $(SRC_NAME)/Makefile ] ; then \
		$(MAKE) -C $(SRC_NAME) distclean ; \
	fi ; \
	rm -f config_done GeoLite2-Country.mmdb*

romfs:
	$(ROMFSINST) $(SRC_NAME)/src/app/tor /usr/sbin/tor
	$(ROMFSINST) -p +x /usr/bin/tor.sh
	mkdir -p $(INSTALLDIR)/usr/share/tor
ifeq ($(CONFIG_FIRMWARE_INCLUDE_TOR_GEOIP),y)
	$(ROMFSINST) $(SRC_NAME)/src/config/geoip /usr/share/tor/geoip
endif
ifeq ($(CONFIG_FIRMWARE_INCLUDE_TOR_GEOIPV6),y)
ifeq ($(CONFIG_FIRMWARE_ENABLE_IPV6),y)
	$(ROMFSINST) $(SRC_NAME)/src/config/geoip6 /usr/share/tor/geoip6
endif
endif

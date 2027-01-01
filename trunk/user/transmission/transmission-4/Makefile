SRC_VER=4.0.5
SRC_NAME=transmission-$(SRC_VER)
SRC_URL=https://github.com/transmission/transmission/archive/refs/tags/$(SRC_VER).tar.xz

THISDIR = $(shell pwd)

COPTS := -Os -ffunction-sections -fdata-sections -fvisibility=hidden -fPIC
CFLAGS += $(COPTS)
CXXFLAGS += $(COPTS) -fvisibility-inlines-hidden
LDFLAGS += -Wl,--gc-sections,-rpath-link,$(STAGEDIR)/lib -lcurl -lssl -lcrypto -lz

all: download_test extract_test config_test

	$(MAKE) -j$(HOST_NCPU) -C $(SRC_NAME)/build && \
	$(MAKE) -C $(SRC_NAME)/build install DESTDIR=$(THISDIR)/install

download_test:
	( if [ ! -f $(SRC_NAME).tar.xz ]; then \
		wget -t5 -T20 --no-check-certificate -O $(SRC_NAME).tar.xz $(SRC_URL); \
	fi )

extract_test:
	( if [ ! -d $(SRC_NAME) ]; then \
		if [ -f $(SRC_NAME).tar.xz ]; then \
			tar -xJf $(SRC_NAME).tar.xz; \
			if [ -d "$(THISDIR)/patches" ]; then \
				find "$(THISDIR)/patches" -type f -name "*.patch" -print0 \
				  | sort -z \
				  | xargs -r -t -0 -n 1 patch -d $(SRC_NAME) -p1 -i; \
			fi; \
		else \
			echo "Error: $(SRC_NAME).tar.xz not found!" && exit 1; \
		fi; \
	fi )

config_test:
	( if [ -f ./config_done ]; then \
		echo "the same configuration"; \
	else \
		$(MAKE) configure && touch config_done; \
	fi )

configure:
	( mkdir -p $(SRC_NAME)/build && cd $(SRC_NAME)/build ; \
	cmake	-DCMAKE_INSTALL_PREFIX:PATH=/ \
		-DENABLE_LIGHTWEIGHT=ON \
		-DENABLE_TESTS=OFF \
		-DENABLE_NLS=OFF \
		-DENABLE_GTK=OFF \
		-DENABLE_MAC=OFF \
		-DENABLE_CLI=OFF \
		-DINSTALL_DOC=OFF \
		-DCMAKE_BUILD_TYPE=Release \
		-DCMAKE_INSTALL_LIBDIR=$(SRC_NAME)/build/lib \
		ZLIB_CFLAGS="-I$(STAGEDIR)/include" \
		ZLIB_LIBS="-L$(STAGEDIR)/lib -lz" \
		-DCMAKE_INSTALL_INCLUDEDIR=$(SRC_NAME)/build/lib/inc \
		-DCMAKE_TOOLCHAIN_FILE=$(ROOTDIR)/include/cross-mipsel-linux.cmake .. \
	)

clean:
	if [ -d $(SRC_NAME)/build ] ; then \
		rm -rf $(SRC_NAME)/build ; \
	fi ; \
	rm -f config_done
	rm -rf install

romfs:
	$(ROMFSINST) $(THISDIR)/install/bin/transmission-daemon /usr/bin/transmission-daemon

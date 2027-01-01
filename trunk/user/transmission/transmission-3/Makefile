SRC_VER=3.07.2
SRC_NAME=transmission-$(SRC_VER)
SRC_URL=https://github.com/Mightnire/transmission-og/releases/download/$(SRC_VER)/transmission-$(SRC_VER).tar.xz

COPTS := -Os -ffunction-sections -fdata-sections -fvisibility=hidden -D_FILE_OFFSET_BITS=64 -D_LARGEFILE64_SOURCE -D_LFS64_LARGEFILE -Wno-implicit-fallthrough
CFLAGS += $(COPTS)
CXXFLAGS += $(COPTS) -fvisibility-inlines-hidden
LDFLAGS += -Wl,--gc-sections,-rpath-link,$(STAGEDIR)/lib

THISDIR = $(shell pwd)

all: download_test extract_test config_test
	$(MAKE) -j$(HOST_NCPU) -C $(SRC_NAME)/build && \
	$(MAKE) -C $(SRC_NAME)/build install DESTDIR=$(THISDIR)/install

download_test:
	( if [ ! -f $(SRC_NAME).tar.xz ]; then \
		wget -t5 --timeout=20 --no-check-certificate -O $(SRC_NAME).tar.xz $(SRC_URL); \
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
			mkdir -p $(SRC_NAME)/third-party/miniupnpc/include/miniupnp ; \
			cp -r $(SRC_NAME)/third-party/miniupnpc/*.h $(SRC_NAME)/third-party/miniupnpc/include/miniupnp ; \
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
	cmake -DCMAKE_TOOLCHAIN_FILE=$(ROOTDIR)/include/cross-mipsel-linux.cmake \
		  -DCMAKE_INSTALL_PREFIX:PATH=/ \
		  -DCMAKE_BUILD_TYPE=Release \
		  -DENABLE_CLI=OFF \
		  -DENABLE_DAEMON=ON \
		  -DENABLE_GTK=OFF \
		  -DENABLE_LIGHTWEIGHT=ON \
		  -DENABLE_NLS=OFF \
		  -DENABLE_QT=OFF \
		  -DENABLE_TESTS=OFF \
		  -DINSTALL_DOC=OFF \
		  -DUSE_SYSTEM_MINIUPNPC=OFF \
		  -DUSE_SYSTEM_NATPMP=OFF \
		  -DUSE_SYSTEM_UTP=OFF \
		  -DWITH_SYSTEMD=OFF \
		  -DWITH_INOTIFY=ON \
		  -DWITH_CRYPTO=openssl \
		  .. \
	)

clean:
	if [ -d $(SRC_NAME)/build ] ; then \
		rm -rf $(SRC_NAME)/build ; \
	fi ; \
	rm -f config_done
	rm -rf install

romfs:
	$(ROMFSINST) $(THISDIR)/install/bin/transmission-daemon /usr/bin/transmission-daemon
	# cp -fP $(ROOTDIR)/../toolchain-mipsel/toolchain-3.4.x/mipsel-linux-uclibc/sysroot/lib/libstdc++.so* $(ROMFSDIR)/lib

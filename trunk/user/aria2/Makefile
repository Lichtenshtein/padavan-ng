SRC_VER=1.37.0
SRC_NAME=aria2-$(SRC_VER)
SRC_URL=https://github.com/aria2/aria2/releases/download/release-$(SRC_VER)/aria2-$(SRC_VER).tar.xz

SRC_ARIA_NG_VER=1.3.15
SRC_ARIA_NG_NAME=AriaNg-$(SRC_ARIA_NG_VER)-AllInOne
SRC_ARIA_NG_URL=https://github.com/mayswind/AriaNg/releases/download/$(SRC_ARIA_NG_VER)/$(SRC_ARIA_NG_NAME).zip

COPTS = -ffunction-sections -fdata-sections -fvisibility=hidden
CFLAGS += $(COPTS)
CXXFLAGS += $(COPTS) -fvisibility-inlines-hidden
LDFLAGS += -Wl,--gc-sections
THISDIR = $(shell pwd)

all: download_test extract_test config_test
	$(MAKE) -j$(HOST_NCPU) -C $(SRC_NAME)

download_test:
	( if [ ! -f $(SRC_NAME).tar.xz ]; then \
		wget -t5 -T20 --no-check-certificate -O $(SRC_NAME).tar.xz $(SRC_URL); \
	fi )
ifeq ($(CONFIG_FIRMWARE_INCLUDE_ARIA_WEB_CONTROL),y)
	( if [ ! -f $(THISDIR)/$(SRC_ARIA_NG_NAME).zip ]; then \
		wget -t5 -T20 --no-check-certificate -O $(SRC_ARIA_NG_NAME).zip $(SRC_ARIA_NG_URL); \
	fi )
endif

extract_test:
	( if [ ! -d $(SRC_NAME) ]; then \
		if [ -f $(SRC_NAME).tar.xz ]; then \
			tar xJf $(SRC_NAME).tar.xz; \
			if [ -d "$(THISDIR)/patches" ]; then \
				find "$(THISDIR)/patches" -type f -name "*.patch" -print0 \
				  | sort -z \
				  | xargs -r -t -0 -n 1 patch -d $(SRC_NAME) -p1 -i; \
			fi; \
		else \
			echo "Error: $(SRC_NAME).tar.xz not found!" && exit 1; \
		fi; \
	fi )
ifeq ($(CONFIG_FIRMWARE_INCLUDE_ARIA_WEB_CONTROL),y)
	( if [ ! -d $(THISDIR)/ariaweb ]; then \
		if [ -f $(THISDIR)/$(SRC_ARIA_NG_NAME).zip ]; then \
			mkdir -p ariaweb; \
			unzip -qq $(SRC_ARIA_NG_NAME).zip -d ariaweb; \
		else \
			echo "Error: $(SRC_ARIA_NG_NAME).zip not found!" && exit 1; \
		fi; \
	fi )
endif

config_test:
	( if [ -f ./config_done ]; then \
		echo "the same configuration"; \
	else \
		$(MAKE) configure && touch config_done; \
	fi )

configure:
	( cd $(SRC_NAME) ; \
	./configure \
		--prefix=/usr \
		--disable-nls \
		--without-libnettle \
		--without-libgmp \
		--without-libgcrypt \
		--without-libexpat \
		--without-libcares \
		--without-libssh2 \
		--without-wintls \
		--without-sqlite3 \
		--without-gnutls \
		--without-libuv \
		--with-libz \
		--with-openssl \
		--with-libxml2 \
		--with-xml-prefix=$(STAGEDIR) \
		--with-libiconv-prefix=$(STAGEDIR) \
		OPENSSL_CFLAGS="-I$(STAGEDIR)/include" \
		OPENSSL_LIBS="-L$(STAGEDIR)/lib -lssl -lcrypto" \
		--host=$(HOST_TARGET) \
		--build=$(HOST_BUILD) ; \
	)

clean:
	if [ -f $(SRC_NAME)/Makefile ] ; then \
		$(MAKE) -C $(SRC_NAME) distclean ; \
	fi ; \
	rm -rf ariaweb
	rm -f config_done

romfs:
ifeq ($(CONFIG_FIRMWARE_INCLUDE_ARIA_WEB_CONTROL),y)
	cp -rf $(THISDIR)/ariaweb $(INSTALLDIR)/www
	rm -f $(INSTALLDIR)/www/ariaweb/LICENSE
	cd $(INSTALLDIR)/www/ariaweb && ln -sf /mnt/aria/config/configuration.js configuration.js
endif
	$(ROMFSINST) $(THISDIR)/$(SRC_NAME)/src/aria2c /usr/bin/aria2c
	$(ROMFSINST) -p +x /usr/bin/aria.sh

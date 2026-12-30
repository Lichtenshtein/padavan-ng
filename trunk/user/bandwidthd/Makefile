SRC_NAME = bandwidthd-2.0.1

THISDIR = $(shell pwd)

CFLAGS += -ffunction-sections -fdata-sections -fvisibility=hidden
LDFLAGS += -Wl,--gc-sections
COPTS := -DNOGRAPH

all: extract_test config_test
	$(MAKE) -j$(HOST_NCPU) -C $(SRC_NAME) COPTS="$(COPTS)"


extract_test:
	( if [ ! -d $(SRC_NAME) ]; then \
		tar xzf $(SRC_NAME).tar.gz; \
		if [ -d "$(THISDIR)/patches" ]; then \
			find "$(THISDIR)/patches" -type f -name "*.patch" -print0 \
			  | sort -z \
			  | xargs -r -t -0 -n 1 patch -d $(SRC_NAME) -p1 -i; \
		fi; \
	fi )

config_test:
	( if [ -f $(SRC_NAME)/config_done ]; then \
		echo "the same configuration"; \
	else \
		$(MAKE) configure && touch $(SRC_NAME)/config_done; \
	fi )

configure:
	( cd $(SRC_NAME) ; \
	autoreconf -fi || autoconf -o configure configure.in || exit 1; \
	chmod +x configure; \
	CPPFLAGS="-I$(STAGEDIR)/include" \
	CFLAGS="$(CFLAGS)" \
	LDFLAGS="-L$(STAGEDIR)/lib $(LDFLAGS)" \
	./configure \
		--prefix=/usr \
		--host=$(HOST_TARGET) \
		--build=$(HOST_BUILD) \
		--disable-shared \
		--enable-static ; \
	)

clean:
	if [ -f $(SRC_NAME)/Makefile ] ; then \
		$(MAKE) -C $(SRC_NAME) distclean ; \
	fi
	rm -rf $(SRC_NAME)

romfs:
	$(ROMFSINST) -p +x $(SRC_NAME)/bandwidthd /usr/bin/bandwidthd
	$(ROMFSINST) $(SRC_NAME)/bandwidthd.conf /etc_ro/bandwidthd.conf
	mkdir -p $(ROMFSDIR)/www/bandwidthd
	$(ROMFSINST) -d $(SRC_NAME)/htdocs /www/bandwidthd

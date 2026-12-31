# https://www.nano-editor.org/dist/latest/

SRC_VER  = 9.4
SRC_NAME = nano-$(SRC_VER)
SRC_URL  = https://www.nano-editor.org/dist/latest/$(SRC_NAME).tar.gz

CFLAGS  += -ffunction-sections -fdata-sections -fvisibility=hidden
LDFLAGS += -Wl,--gc-sections

THISDIR  = $(shell pwd)

all: download_test extract_test config_test
	$(MAKE) -j$(HOST_NCPU) -C $(SRC_NAME)

download_test:
	( if [ ! -f $(SRC_NAME).tar.gz ]; then \
		wget -t5 -T20 --no-check-certificate -O $(SRC_NAME).tar.gz $(SRC_URL) \
			|| rm -f $(SRC_NAME).tar.gz; \
	fi )

extract_test:
	( if [ ! -d $(SRC_NAME) ]; then \
		tar xzf $(SRC_NAME).tar.gz; \
		if [ -d patches ] && [ "$$(ls -A patches/*.patch 2>/dev/null)" ]; then \
			find $(THISDIR)/patches -type f -name '*.patch' -print0 \
			  | sort -z \
			  | xargs -t -0 -n 1 patch -d $(SRC_NAME) -p1 -i; \
		fi \
	fi )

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
		--enable-tiny \
		--enable-utf8 \
		--disable-nls \
		NCURSESW_CFLAGS="-I$(STAGEDIR)/include" \
		NCURSESW_LIBS="-L$(STAGEDIR)/lib -lncursesw" \
		PKG_CONFIG_LIBDIR="$(STAGEDIR)/lib/pkgconfig/" \
		--host=$(HOST_TARGET) \
		--build=$(HOST_BUILD) ; \
		ac_cv_header_sys_random_h=no \
		ac_cv_func_getrandom=no ; \
	)

clean:
	if [ -f $(SRC_NAME)/Makefile ]; then \
		$(MAKE) -C $(SRC_NAME) distclean; \
	fi ; \
	rm -f config_done

romfs:
	$(ROMFSINST) -p +x $(THISDIR)/$(SRC_NAME)/src/nano /usr/bin/nano

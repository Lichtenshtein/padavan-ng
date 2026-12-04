# https://libevent.org
# https://github.com/libevent/libevent

SRC_VER = 2.2.2-alpha
SRC_NAME=libevent-$(SRC_VER)
SRC_URL=https://github.com/libevent/libevent/releases/download/release-$(SRC_VER)/$(SRC_NAME).tar.gz

# Extract major and minor versions (for example, 2.1 or 2.2) automatically
LIB_VER = $(word 1,$(subst ., ,$(SRC_VER))).$(word 2,$(subst ., ,$(SRC_VER)))

all: download_test extract_test config_test
	$(MAKE) -j$(HOST_NCPU) -C $(SRC_NAME)

download_test:
	( if [ ! -f $(SRC_NAME).tar.gz ]; then \
		wget -t5 --timeout=20 --no-check-certificate -O $(SRC_NAME).tar.gz $(SRC_URL) \
			|| rm -f $(SRC_NAME).tar.gz; \
	fi )

extract_test:
	( if [ ! -d $(SRC_NAME) ]; then \
		tar zxf $(SRC_NAME).tar.gz; \
		if [ -d "$(shell pwd)"/patches ]; then \
			find "$(shell pwd)"/patches -type f -name '*.patch' -print0 \
			  | sort -z \
			  | xargs -r -t -0 -n 1 patch -d $(SRC_NAME) -p1 -i; \
		fi; \
	fi )

config_test:
	( if [ -f ./config_done ]; then \
		echo "the same configuration"; \
	else \
		make configure && touch config_done; \
	fi )

configure:
	( cd $(SRC_NAME); \
	./autogen.sh; \
	./configure \
		--prefix= \
		--disable-static \
		--enable-shared \
		--disable-debug-mode \
		--disable-openssl \
		--disable-samples \
		--disable-libevent-regress \
		--host=$(HOST_TARGET) \
		--build=$(HOST_BUILD); \
	)

clean:
	if [ -f $(SRC_NAME)/Makefile ]; then \
		$(MAKE) -C $(SRC_NAME) distclean; \
	fi ; \
	rm -f config_done

install:
	$(MAKE) -C $(SRC_NAME) install DESTDIR=$(STAGEDIR)

romfs:
	cp -fP $(DESTDIR)/lib/libevent-$(LIB_VER).so* $(ROMFSDIR)/lib
	cp -fP $(DESTDIR)/lib/libevent.so $(ROMFSDIR)/lib


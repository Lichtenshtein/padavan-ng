SRC_VER=5.9.14
SRC_NAME=strongswan-$(SRC_VER)
SRC_URL=https://download.strongswan.org/$(SRC_NAME).tar.bz2

THISDIR = $(shell pwd)

COPTS := $(if $(CONFIG_CC_OPTIMIZE_FOR_SIZE),-Os,-O2)
EXTRA_FLAGS := -ffunction-sections -fdata-sections -fvisibility=hidden $(if $(CONFIG_IPV6),-DCONFIG_IPV6,)

CFLAGS   := $(COPTS) $(filter-out -O%, $(CFLAGS)) $(EXTRA_FLAGS)
LDFLAGS += -Wl,--gc-sections,-L$(STAGEDIR)/lib,-rpath-link=$(THISDIR)/$(SRC_NAME)/src/libtls/.libs -lcrypto

all: download_test extract_test config_test
	$(MAKE) -j$(HOST_NCPU) -C $(SRC_NAME)
	$(MAKE) -C $(SRC_NAME) install-strip DESTDIR=$(THISDIR)/install

download_test:
	( if [ ! -f $(SRC_NAME).tar.bz2 ]; then \
		wget -t5 -T20 --no-check-certificate -O $(SRC_NAME).tar.bz2 $(SRC_URL) \
			|| rm -f $(SRC_NAME).tar.bz2; \
	fi )

extract_test:
	( if [ ! -d $(SRC_NAME) ]; then \
		tar xjf $(SRC_NAME).tar.bz2; \
		if [ -d $(THISDIR)/patches ]; then \
			find $(THISDIR)/patches -type f -name "*.patch" -print0 \
			  | sort -z \
			  | xargs -r -t -0 -n 1 patch -d $(SRC_NAME) -p1 -i; \
		fi; \
	fi )

config_test:
	( if [ -f config_done ]; then \
		echo "the same configuration"; \
	else \
		$(MAKE) configure && touch config_done; \
	fi )

configure:
	( cd $(SRC_NAME) ; \
	PKG_CONFIG_PATH=$(STAGEDIR)/lib/pkgconfig \
	./configure \
		--with-sysroot=$(STAGEDIR) \
		--prefix=/usr \
		--sysconfdir=/etc/storage/strongswan \
		--disable-pki \
		--disable-fips-prf \
		--disable-botan \
		--disable-gmp \
		--disable-rc2 \
		--disable-cmac \
		--disable-xcbc \
		--disable-scepclient \
		--disable-vici \
		--disable-swanctl \
		--disable-dnskey \
		--disable-pgp \
		--disable-sshkey \
		--disable-constraints \
		--disable-revocation \
		--disable-random \
		--disable-des \
		--disable-aes \
		--disable-md5 \
		--disable-sha1 \
		--disable-sha2 \
		--disable-pkcs7 \
		--disable-pkcs12 \
		--disable-hmac \
		--enable-dhcp \
		--enable-farp \
		--enable-openssl \
		--enable-eap-dynamic \
		--enable-eap-identity \
		--enable-eap-tls \
		--enable-eap-mschapv2 \
		--enable-xauth-eap \
		--enable-xauth-noauth \
		--enable-systime-fix \
		--enable-monolithic \
		--with-resolv-conf=/etc/resolv.conf \
		--host=$(HOST_TARGET) \
		--build=$(HOST_BUILD) ; \
	)

clean:
	if [ -f $(SRC_NAME)/Makefile ] ; then \
		$(MAKE) -C $(SRC_NAME) clean ; \
	fi ;
	rm -f config_done

romfs:
	mkdir -p $(INSTALLDIR)/usr/lib/ipsec
	mkdir -p $(INSTALLDIR)/usr/libexec/ipsec
	cp -fP $(THISDIR)/install/usr/lib/ipsec/*.so.0* $(ROMFSDIR)/usr/lib/ipsec/
	$(ROMFSINST) -x $(THISDIR)/install/usr/sbin/ipsec /usr/sbin/ipsec
	$(ROMFSINST) $(THISDIR)/install/usr/libexec/ipsec/charon /usr/libexec/ipsec/charon
	$(ROMFSINST) $(THISDIR)/install/usr/libexec/ipsec/starter /usr/libexec/ipsec/starter
	$(ROMFSINST) $(THISDIR)/install/usr/libexec/ipsec/stroke /usr/libexec/ipsec/stroke
	$(ROMFSINST) $(THISDIR)/install/usr/libexec/ipsec/_updown /usr/libexec/ipsec/_updown

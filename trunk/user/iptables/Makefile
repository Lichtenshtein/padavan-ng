# https://www.netfilter.org

SRC_NAME=iptables-1.8.10
SRC_URL=https://www.netfilter.org/pub/iptables/$(SRC_NAME).tar.xz

CFLAGS  += -ffunction-sections -fdata-sections -fvisibility=hidden
LDFLAGS += -Wl,--gc-sections

THISDIR = $(shell pwd)

#all: download_test extract_test config_test
all: config_test
	$(MAKE) -j$(HOST_NCPU) -C $(SRC_NAME)
	$(MAKE) -C $(SRC_NAME) install DESTDIR=$(STAGEDIR)

download_test:
	( if [ ! -f $(SRC_NAME).tar.xz ]; then \
		wget -t5 -T20 --no-check-certificate -O $(SRC_NAME).tar.xz $(SRC_URL) \
			|| rm -f $(SRC_NAME).tar.xz; \
	fi )

extract_test:
	( if [ ! -d $(SRC_NAME) ]; then \
		tar xJf $(SRC_NAME).tar.xz; \
		if [ -d "$(shell pwd)"/patches ]; then \
			find "$(shell pwd)"/patches -type f -name "*.patch" -print0 \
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

define set_ext
	$(if $($1), \
		$(foreach ext,$2, \
			cp -f $(THISDIR)/$(SRC_NAME)/extensions/disabled/$(ext)* $(THISDIR)/$(SRC_NAME)/extensions 2>/dev/null || :; \
		), \
		$(foreach ext,$2, \
			rm -f $(THISDIR)/$(SRC_NAME)/extensions/$(ext)*; \
		) \
	)
endef

configure:
	$(call set_ext,CONFIG_FIRMWARE_INCLUDE_IPSET,libxt_set. libxt_SET.)
	$(call set_ext,CONFIG_FIRMWARE_INCLUDE_XFRM,libxt_policy. libipt_ah. libip6t_ah. libxt_esp.)
	$(call set_ext,CONFIG_FIRMWARE_INCLUDE_QOS,libxt_CLASSIFY.)
	$(call set_ext,CONFIG_FIRMWARE_INCLUDE_IMQ,libxt_IMQ.)
	$(call set_ext,CONFIG_NETFILTER_XT_MATCH_CONNTRACK,libxt_conntrack.)
	$(call set_ext,CONFIG_NETFILTER_XT_MATCH_PHYSDEV,libxt_physdev.)
	$(call set_ext,CONFIG_NETFILTER_XT_MATCH_STRING,libxt_string.)
	$(call set_ext,CONFIG_NETFILTER_XT_MATCH_SOCKET,libxt_socket.)
	$(call set_ext,CONFIG_NETFILTER_XT_TARGET_NFQUEUE,libxt_NFQUEUE.)
	$(call set_ext,CONFIG_NETFILTER_XT_TARGET_TPROXY,libxt_TPROXY.)
	( cd $(SRC_NAME) ; \
	./autogen.sh ; \
	./configure \
		--prefix= \
		--enable-static \
		--disable-shared \
		--disable-nftables \
		--disable-connlabel \
		--with-xt-lock-name=/var/lock/xtables.lock \
		--with-xtlibdir=/usr/lib/xtables \
		--with-kernel=$(ROOTDIR)/$(LINUXDIR) \
		$(if $(CONFIG_IPV6),--enable-ipv6,--disable-ipv6) \
		--host=$(HOST_TARGET) \
		--build=$(HOST_BUILD) ; \
	)

clean:
	if [ -f $(SRC_NAME)/Makefile ] ; then \
		$(MAKE) -C $(SRC_NAME) distclean ; \
	fi ; \
	rm -f config_done

romfs:
	mkdir -p $(ROMFSDIR)/usr/lib/xtables
	$(ROMFSINST) $(THISDIR)/$(SRC_NAME)/iptables/xtables-legacy-multi /bin/xtables-legacy-multi
	$(ROMFSINST) -s xtables-legacy-multi /bin/iptables
	$(ROMFSINST) -s xtables-legacy-multi /bin/iptables-restore
	$(ROMFSINST) -s xtables-legacy-multi /bin/iptables-save
ifdef CONFIG_IPV6
	$(ROMFSINST) -s xtables-legacy-multi /bin/ip6tables
	$(ROMFSINST) -s xtables-legacy-multi /bin/ip6tables-restore
	$(ROMFSINST) -s xtables-legacy-multi /bin/ip6tables-save
endif

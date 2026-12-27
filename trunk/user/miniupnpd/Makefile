# http://miniupnp.free.fr

SRC_VER=2.3.14
SRC_NAME=miniupnpd-$(SRC_VER)
SRC_URL=https://github.com/miniupnp/miniupnp/releases/download/miniupnpd_2_3_14/$(SRC_NAME).tar.gz

CFLAGS += -ffunction-sections -fdata-sections -fvisibility=hidden
CFLAGS += -D'arc4random_uniform(x)=(rand()%(x))'
LDFLAGS += -Wl,--gc-sections

THISDIR = $(shell pwd)

# reference to iptables package
IPT_VERSION:=iptables-1.8.10
IPTABLESPATH=$(ROOTDIR)/user/iptables/$(IPT_VERSION)

# disable support IPv6 yet, because no profit w/o IGDv2
# e.g. Windows not supported IGDv2 and UPnP not worked
ENABLE_IPV6:=0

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
		echo "miniupnpd already configured"; \
	else \
		$(MAKE) configure && touch config_done; \
	fi )

configure:
	cd $(SRC_NAME) && ./configure \
		--firewall=iptables \
		--iptablespath=$(IPTABLESPATH) \
		--vendorcfg \
		--portinuse \
		--leasefile \
		--disable-pppconn \
		--disable-tests \
		$(if $(filter 1,$(ENABLE_IPV6)),--ipv6)

clean:
	( if [ -d $(SRC_NAME) ]; then \
		$(MAKE) -C $(SRC_NAME) clean; \
	fi )
	rm -f config_done miniupnpd

romfs:
	$(ROMFSINST) $(SRC_NAME)/miniupnpd /usr/bin/miniupnpd

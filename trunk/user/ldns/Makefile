# ====================================================================
# Padavan Makefile for ldns (Optimized for GitHub Actions)
# ====================================================================

PKG_NAME:=ldns
PKG_VERSION:=1.9.2
PKG_RELEASE:=1

PKG_SOURCE:=$(PKG_NAME)-$(PKG_VERSION).tar.gz
PKG_SOURCE_URL:=https://www.nlnetlabs.nl/downloads/ldns/
PKG_BUILD_DIR:=$(shell pwd)/$(PKG_NAME)-$(PKG_VERSION)

CFLAGS += -ffunction-sections -fdata-sections -fvisibility=hidden
LDFLAGS += -Wl,--gc-sections

THISDIR=$(shell pwd)

.PHONY: all download extract config_test clean romfs

all: config_test
	$(MAKE) -C $(PKG_BUILD_DIR)

download:
	@if [ ! -f $(PKG_SOURCE) ]; then \
		echo "Downloading $(PKG_SOURCE)..."; \
		curl -sL $(PKG_SOURCE_URL)$(PKG_SOURCE) -o $(PKG_SOURCE); \
	fi

extract: download
	@if [ ! -d $(PKG_BUILD_DIR) ]; then \
		echo "Extracting $(PKG_SOURCE)..."; \
		tar -zxf $(PKG_SOURCE); \
	fi

config_test: extract
	@if [ ! -f $(PKG_BUILD_DIR)/Makefile ]; then \
		cd $(PKG_BUILD_DIR) && \
		./configure \
			--host=$(HOST_TARGET) \
			--build=$(HOST_BUILD) \
			--prefix=/usr \
			--with-drill \
			--disable-shared \
			--enable-static \
			--disable-gost \
			--disable-ecdsa \
			--disable-ed25519 \
			--with-ssl=$(STAGEDIR) \
			CC="$(CC)" \
			CFLAGS="$(CFLAGS) -I$(STAGEDIR)/include" \
			LDFLAGS="$(LDFLAGS) -L$(STAGEDIR)/lib"; \
	fi

clean:
	if [ -f $(PKG_BUILD_DIR)/Makefile ]; then \
		$(MAKE) -C $(PKG_BUILD_DIR) clean; \
	fi
	rm -rf $(PKG_BUILD_DIR) $(PKG_SOURCE)

# Извлечь сгенерированный инструмент drill и прошить его в прошивку, одновременно создав программную ссылку dig
romfs:
	$(ROMFSINST) -p +x $(PKG_BUILD_DIR)/drill/drill /usr/bin/drill
	# Создать в ссылку с именем dig, указывающую на drill
	$(ROMFSINST) -s /usr/bin/drill /usr/bin/dig
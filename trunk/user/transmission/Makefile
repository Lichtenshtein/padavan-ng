WEB_CONTROL_VER=1.7.0
WEB_CONTROL_MIN_VER=1.6.1-min
WEB_VER=2.3.2

all:
ifeq ($(CONFIG_FIRMWARE_INCLUDE_TRANSMISSION),y)
	$(MAKE) -C transmission-4 all
endif
ifeq ($(CONFIG_FIRMWARE_INCLUDE_TRANSMISSION_V3),y)
	$(MAKE) -C transmission-3 all
endif

clean:
	for i in transmission-3 transmission-4; do \
		if [ -d $$i ]; then \
			$(MAKE) -C $$i clean; \
		fi; \
	done

romfs:
ifeq ($(CONFIG_FIRMWARE_INCLUDE_TRANSMISSION),y)
	$(MAKE) -C transmission-4 romfs
	$(call install_web_ui,public_html,transmission-4)
endif
ifeq ($(CONFIG_FIRMWARE_INCLUDE_TRANSMISSION_V3),y)
	$(MAKE) -C transmission-3 romfs
	$(call install_web_ui,web,transmission-3)
endif
	$(ROMFSINST) -p +x /usr/bin/transmission.sh

define install_web_ui
	mkdir -p $(INSTALLDIR)/usr/share/transmission/$(1)
ifeq ($(CONFIG_FIRMWARE_INCLUDE_TRANSMISSION_WEB_NEW),y)
	tar -xJf web/transmission-web-v$(WEB_VER).tar.xz --strip-components=1 -C $(INSTALLDIR)/usr/share/transmission/$(1)
else ifeq ($(CONFIG_FIRMWARE_INCLUDE_TRANSMISSION_WEB_CONTROL_MIN),y)
ifeq ($(2),transmission-3)
	tar -xJf web/transmission-web-control-$(WEB_CONTROL_MIN_VER).tar.xz --strip-components=1 -C $(INSTALLDIR)/usr/share/transmission/$(1)
else
	tar -xJf web/transmission-web-control-$(WEB_CONTROL_VER).tar.xz --strip-components=1 -C $(INSTALLDIR)/usr/share/transmission/$(1)
endif
else ifeq ($(CONFIG_FIRMWARE_INCLUDE_TRANSMISSION_WEB_CONTROL),y)
	tar -xJf web/transmission-web-control-$(WEB_CONTROL_VER).tar.xz --strip-components=1 -C $(INSTALLDIR)/usr/share/transmission/$(1)
else
	cp -rf $(2)/install/usr/share/transmission/* $(INSTALLDIR)/usr/share/transmission/
	rm -f $(INSTALLDIR)/usr/share/transmission/web/LICENSE
	rm -f $(INSTALLDIR)/usr/share/transmission/public_html/LICENSE
endif
endef

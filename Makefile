VERSION = 0.1.0
NAME = caffeinate-gnome
ROOT = build/$(NAME)_$(VERSION)_all
.PHONY: test deb
test:
	sh -n bin/$(NAME)
	sh tests/test.sh
deb: test
	install -Dm755 bin/$(NAME) $(ROOT)/usr/bin/$(NAME)
	install -Dm644 LICENSE $(ROOT)/usr/share/doc/$(NAME)/copyright
	install -Dm644 README.md $(ROOT)/usr/share/doc/$(NAME)/README.md
	mkdir -p $(ROOT)/DEBIAN
	sed 's/@VERSION@/$(VERSION)/g' control.in > $(ROOT)/DEBIAN/control
	dpkg-deb --root-owner-group --build $(ROOT)

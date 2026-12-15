.PHONY: screenshots

APP_ID = "de.tnmgl.ntodotxt"
FDROID_REPO = "${HOME}/Downloads/nosync/fdroiddata"

licenses:
	dart pub global activate dart_pubspec_licenses
	generate

icon:
	flutter pub run flutter_launcher_icons

integration_env_configure:
	docker exec -it -u www-data nextcloud_local php occ config:system:set trusted_domains 2 --value=10.0.2.2

screenshots:
	flutter emulators --launch "Pixel_7_API_34_extension_level_7_x86_64" && sleep 10
	flutter drive \
		--driver=test_driver/screenshot_integration_test.dart \
		--target=integration_test/screenshot_integration_test.dart || true
	adb emu kill

preview_screenshots:
	flutter emulators --launch "Pixel_7_API_34_extension_level_7_x86_64" && sleep 10
	flutter drive \
		--driver=test_driver/screenshot_integration_test.dart \
		--target=integration_test/preview_app_integration_test.dart || true
	adb emu kill
.PHONY: dev dev-release staging prod build-dev build-staging build-prod format analyze test check get clean

dev:
	flutter run --dart-define-from-file=.env.dev.json

dev-release:
	flutter run --release --dart-define-from-file=.env.dev.json

staging:
	flutter run --dart-define-from-file=.env.staging.json

prod:
	flutter run --dart-define-from-file=.env.prod.json

build-dev:
	flutter build apk --release --no-tree-shake-icons --dart-define-from-file=.env.dev.json

build-staging:
	flutter build apk --release --no-tree-shake-icons --dart-define-from-file=.env.staging.json

build-prod:
	flutter build appbundle --release --no-tree-shake-icons --dart-define-from-file=.env.prod.json

format:
	dart format .

analyze:
	flutter analyze

test:
	flutter test

check: format analyze test

get:
	flutter pub get

clean:
	flutter clean

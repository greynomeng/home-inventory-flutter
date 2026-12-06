import 'package:flutter_test/flutter_test.dart';
import 'package:home_inventory/models/item.dart';
import 'package:home_inventory/screens/items_screen.dart';
import 'package:home_inventory/services/api_service.dart';
import 'package:home_inventory/services/image_service.dart';
import 'package:home_inventory/utils/app_config.dart';
import 'package:home_inventory/widgets/item_form.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('resolves legacy photo filenames without changing existing URLs', () {
    final service = ImageService();

    expect(
      service.absolutePhotoUrl('legacy.jpg'),
      '${AppConfig.baseUrl}/photos/legacy.jpg',
    );
    expect(
      service.absolutePhotoUrl('/photos/uploaded.jpg'),
      '${AppConfig.baseUrl}/photos/uploaded.jpg',
    );
    expect(
      service.absolutePhotoUrl('photos/uploaded.jpg'),
      '${AppConfig.baseUrl}/photos/uploaded.jpg',
    );
    expect(
      service.absolutePhotoUrl('https://example.com/photo.jpg'),
      'https://example.com/photo.jpg',
    );
  });

  testWidgets('item list uses the photo directory for legacy filenames', (
    tester,
  ) async {
    final client = MockClient((request) async {
      if (request.url.path == AppConfig.itemsEndpoint) {
        return http.Response(
          '[{"name":"Legacy","photo":"legacy.jpg"},'
          '{"name":"No photo","photo":"no-image.png"}]',
          200,
        );
      }
      return http.Response('[]', 200);
    });
    final apiService = ApiService(client: client);
    addTearDown(apiService.dispose);

    await tester.pumpWidget(
      MaterialApp(home: ItemsScreen(apiService: apiService)),
    );
    await tester.pump();

    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as NetworkImage).url,
      '${AppConfig.baseUrl}/photos/legacy.jpg',
    );
    expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget);
  });

  testWidgets('edit preview uses the photo directory for legacy filenames', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ItemForm(
          initialItem: const Item(name: 'Legacy', photo: 'legacy.jpg'),
          categories: const [],
          locations: const [],
          onSave: (_) async {},
        ),
      ),
    );

    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as NetworkImage).url,
      '${AppConfig.baseUrl}/photos/legacy.jpg',
    );
  });

  testWidgets('edit form displays legacy and uploaded additional images', (
    tester,
  ) async {
    final item = Item.fromJson({
      'id': 37,
      'name': 'Item',
      'images': [
        {'id': 1, 'itemId': 37, 'image_file': 'legacy.jpg', 'caption': 'Front'},
        {'image': '/images/uploaded.jpg', 'caption': 'Side'},
        {'image': 'https://example.com/image.jpg', 'caption': 'Other'},
      ],
    });

    await tester.pumpWidget(
      MaterialApp(
        home: ItemForm(
          initialItem: item,
          categories: const [],
          locations: const [],
          onSave: (_) async {},
        ),
      ),
    );

    final urls = tester
        .widgetList<Image>(find.byType(Image))
        .map((image) => (image.image as NetworkImage).url);
    expect(urls, [
      '${AppConfig.baseUrl}/images/legacy.jpg',
      '${AppConfig.baseUrl}/images/uploaded.jpg',
      'https://example.com/image.jpg',
    ]);
    expect(find.text('Front'), findsOneWidget);
    expect(find.text('No additional images or receipts.'), findsNothing);
  });
}

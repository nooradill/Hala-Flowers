import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

// A real Wikipedia API: extracts, article title and reference photo.
class FlowerApi {
  Future<Map<String, dynamic>> getData(String article) async {
    final data = await request({'titles': article, 'redirects': '1'});
    final pages = data['query']?['pages'] as List?;
    if (pages != null && pages.isNotEmpty) {
      final page = pages.first as Map<String, dynamic>;
      if (page['missing'] != true &&
          page['pageprops']?['disambiguation'] == null &&
          (page['extract'] ?? '').toString().isNotEmpty) {
        return page;
      }
    }
    // If an exact title is missing, look for a possible flower article.
    final search = await request({
      'generator': 'search',
      'gsrsearch': '$article flower',
      'gsrnamespace': '0',
      'gsrlimit': '1',
    });
    final results = search['query']?['pages'] as List?;
    if (results != null && results.isNotEmpty) {
      final page = results.first as Map<String, dynamic>;
      if (page['pageprops']?['disambiguation'] == null &&
          (page['extract'] ?? '').toString().isNotEmpty) {
        return page;
      }
    }
    throw Exception('No matching article found.');
  }

  Future<Map<String, dynamic>> request(Map<String, String> query) async {
    final url = Uri.https('en.wikipedia.org', '/w/api.php', {
      'action': 'query',
      'prop': 'extracts|pageimages|info|pageprops',
      'exintro': '1',
      'explaintext': '1',
      'exsentences': '4',
      'piprop': 'thumbnail|name',
      'pithumbsize': '640',
      'pilicense': 'free',
      'inprop': 'url',
      'ppprop': 'disambiguation',
      'format': 'json',
      'formatversion': '2',
      'origin': '*',
      ...query,
    });
    final response = await http
        .get(
          url,
          headers: kIsWeb
              ? null
              : {
                  'User-Agent':
                      'HalaFlowersStudentProject/1.0 educational Flutter demo',
                },
        )
        .timeout(const Duration(seconds: 18));
    if (response.statusCode != 200) throw Exception('Wikipedia unavailable.');
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}

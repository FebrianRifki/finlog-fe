class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  static const String users = '/users';
  static String userById(int id) => '/users/$id';
}


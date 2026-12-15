import '../api/graphql_client.dart';

String errorMessage(Object error) {
  if (error is GraphqlException) return error.message;
  return 'An error occurred while loading data.';
}

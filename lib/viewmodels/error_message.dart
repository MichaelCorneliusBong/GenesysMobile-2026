import '../api/graphql_client.dart';

/// Turns an error object from the data layer into text for the View.
String errorMessage(Object error) {
  if (error is GraphqlException) return error.message;
  return 'An error occurred while loading data.';
}

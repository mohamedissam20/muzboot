import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_search_result_entity.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';

class SearchConversationsByNameUseCase {
  final ConversationsRepositoryAbstraction repository;

  const SearchConversationsByNameUseCase({required this.repository});

  Future<Either<Failure, List<ConversationSearchResultEntity>>> call({
    required String userId,
    required String searchText,
    required CancelToken cancelToken,
  }) {
    return repository.searchConversationsByName(
      userId: userId,
      searchText: searchText,
      cancelToken: cancelToken,
    );
  }
}

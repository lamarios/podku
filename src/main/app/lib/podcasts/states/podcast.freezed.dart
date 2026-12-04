// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'podcast.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PodcastState {

 Podcast? get podcast; bool get loading; bool get subscribing; bool get newestFirst; bool get unplayedOnly; bool get searching; String get searchQuery; dynamic get error; StackTrace? get stackTrace;
/// Create a copy of PodcastState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PodcastStateCopyWith<PodcastState> get copyWith => _$PodcastStateCopyWithImpl<PodcastState>(this as PodcastState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PodcastState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PodcastState&&(identical(other.podcast, _this.podcast) || other.podcast == _this.podcast)&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.subscribing, _this.subscribing) || other.subscribing == _this.subscribing)&&(identical(other.newestFirst, _this.newestFirst) || other.newestFirst == _this.newestFirst)&&(identical(other.unplayedOnly, _this.unplayedOnly) || other.unplayedOnly == _this.unplayedOnly)&&(identical(other.searching, _this.searching) || other.searching == _this.searching)&&(identical(other.searchQuery, _this.searchQuery) || other.searchQuery == _this.searchQuery)&&const DeepCollectionEquality().equals(other.error, _this.error)&&(identical(other.stackTrace, _this.stackTrace) || other.stackTrace == _this.stackTrace));
}


@override
int get hashCode {
  final _this = this as PodcastState;
  return Object.hash(runtimeType,_this.podcast,_this.loading,_this.subscribing,_this.newestFirst,_this.unplayedOnly,_this.searching,_this.searchQuery,const DeepCollectionEquality().hash(_this.error),_this.stackTrace);
}

@override
String toString() {
  final _this = this as PodcastState;
  return 'PodcastState(podcast: ${_this.podcast}, loading: ${_this.loading}, subscribing: ${_this.subscribing}, newestFirst: ${_this.newestFirst}, unplayedOnly: ${_this.unplayedOnly}, searching: ${_this.searching}, searchQuery: ${_this.searchQuery}, error: ${_this.error}, stackTrace: ${_this.stackTrace})';
}


}

/// @nodoc
abstract mixin class $PodcastStateCopyWith<$Res>  {
  factory $PodcastStateCopyWith(PodcastState value, $Res Function(PodcastState) _then) = _$PodcastStateCopyWithImpl;
@useResult
$Res call({
 Podcast? podcast, bool loading, bool subscribing, bool newestFirst, bool unplayedOnly, bool searching, String searchQuery, dynamic error, StackTrace? stackTrace
});




}
/// @nodoc
class _$PodcastStateCopyWithImpl<$Res>
    implements $PodcastStateCopyWith<$Res> {
  _$PodcastStateCopyWithImpl(this._self, this._then);

  final PodcastState _self;
  final $Res Function(PodcastState) _then;

/// Create a copy of PodcastState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? podcast = freezed,Object? loading = null,Object? subscribing = null,Object? newestFirst = null,Object? unplayedOnly = null,Object? searching = null,Object? searchQuery = null,Object? error = freezed,Object? stackTrace = freezed,}) {
  return _then(PodcastState(
podcast: freezed == podcast ? _self.podcast : podcast // ignore: cast_nullable_to_non_nullable
as Podcast?,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,subscribing: null == subscribing ? _self.subscribing : subscribing // ignore: cast_nullable_to_non_nullable
as bool,newestFirst: null == newestFirst ? _self.newestFirst : newestFirst // ignore: cast_nullable_to_non_nullable
as bool,unplayedOnly: null == unplayedOnly ? _self.unplayedOnly : unplayedOnly // ignore: cast_nullable_to_non_nullable
as bool,searching: null == searching ? _self.searching : searching // ignore: cast_nullable_to_non_nullable
as bool,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as dynamic,stackTrace: freezed == stackTrace ? _self.stackTrace : stackTrace // ignore: cast_nullable_to_non_nullable
as StackTrace?,
  ));
}

}


/// Adds pattern-matching-related methods to [PodcastState].
extension PodcastStatePatterns on PodcastState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PodcastState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PodcastState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PodcastState value)  $default,){
final _that = this;
switch (_that) {
case _PodcastState():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PodcastState value)?  $default,){
final _that = this;
switch (_that) {
case _PodcastState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Podcast? podcast,  bool loading,  bool subscribing,  bool newestFirst,  bool unplayedOnly,  bool searching,  String searchQuery,  dynamic error,  StackTrace? stackTrace)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PodcastState() when $default != null:
return $default(_that.podcast,_that.loading,_that.subscribing,_that.newestFirst,_that.unplayedOnly,_that.searching,_that.searchQuery,_that.error,_that.stackTrace);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Podcast? podcast,  bool loading,  bool subscribing,  bool newestFirst,  bool unplayedOnly,  bool searching,  String searchQuery,  dynamic error,  StackTrace? stackTrace)  $default,) {final _that = this;
switch (_that) {
case _PodcastState():
return $default(_that.podcast,_that.loading,_that.subscribing,_that.newestFirst,_that.unplayedOnly,_that.searching,_that.searchQuery,_that.error,_that.stackTrace);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Podcast? podcast,  bool loading,  bool subscribing,  bool newestFirst,  bool unplayedOnly,  bool searching,  String searchQuery,  dynamic error,  StackTrace? stackTrace)?  $default,) {final _that = this;
switch (_that) {
case _PodcastState() when $default != null:
return $default(_that.podcast,_that.loading,_that.subscribing,_that.newestFirst,_that.unplayedOnly,_that.searching,_that.searchQuery,_that.error,_that.stackTrace);case _:
  return null;

}
}

}

/// @nodoc


class _PodcastState extends PodcastState implements WithError {
  const _PodcastState({this.podcast, this.loading = true, this.subscribing = false, this.newestFirst = true, this.unplayedOnly = false, this.searching = false, this.searchQuery = '', this.error, this.stackTrace}): super._();
  

@override final  Podcast? podcast;
@override@JsonKey() final  bool loading;
@override@JsonKey() final  bool subscribing;
@override@JsonKey() final  bool newestFirst;
@override@JsonKey() final  bool unplayedOnly;
@override@JsonKey() final  bool searching;
@override@JsonKey() final  String searchQuery;
@override final  dynamic error;
@override final  StackTrace? stackTrace;

/// Create a copy of PodcastState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PodcastStateCopyWith<_PodcastState> get copyWith => __$PodcastStateCopyWithImpl<_PodcastState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PodcastState&&(identical(other.podcast, podcast) || other.podcast == podcast)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.subscribing, subscribing) || other.subscribing == subscribing)&&(identical(other.newestFirst, newestFirst) || other.newestFirst == newestFirst)&&(identical(other.unplayedOnly, unplayedOnly) || other.unplayedOnly == unplayedOnly)&&(identical(other.searching, searching) || other.searching == searching)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&const DeepCollectionEquality().equals(other.error, error)&&(identical(other.stackTrace, stackTrace) || other.stackTrace == stackTrace));
}


@override
int get hashCode {
    return Object.hash(runtimeType,podcast,loading,subscribing,newestFirst,unplayedOnly,searching,searchQuery,const DeepCollectionEquality().hash(error),stackTrace);
}

@override
String toString() {
    return 'PodcastState(podcast: $podcast, loading: $loading, subscribing: $subscribing, newestFirst: $newestFirst, unplayedOnly: $unplayedOnly, searching: $searching, searchQuery: $searchQuery, error: $error, stackTrace: $stackTrace)';
}


}

/// @nodoc
abstract mixin class _$PodcastStateCopyWith<$Res> implements $PodcastStateCopyWith<$Res> {
  factory _$PodcastStateCopyWith(_PodcastState value, $Res Function(_PodcastState) _then) = __$PodcastStateCopyWithImpl;
@override @useResult
$Res call({
 Podcast? podcast, bool loading, bool subscribing, bool newestFirst, bool unplayedOnly, bool searching, String searchQuery, dynamic error, StackTrace? stackTrace
});




}
/// @nodoc
class __$PodcastStateCopyWithImpl<$Res>
    implements _$PodcastStateCopyWith<$Res> {
  __$PodcastStateCopyWithImpl(this._self, this._then);

  final _PodcastState _self;
  final $Res Function(_PodcastState) _then;

/// Create a copy of PodcastState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? podcast = freezed,Object? loading = null,Object? subscribing = null,Object? newestFirst = null,Object? unplayedOnly = null,Object? searching = null,Object? searchQuery = null,Object? error = freezed,Object? stackTrace = freezed,}) {
  return _then(_PodcastState(
podcast: freezed == podcast ? _self.podcast : podcast // ignore: cast_nullable_to_non_nullable
as Podcast?,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,subscribing: null == subscribing ? _self.subscribing : subscribing // ignore: cast_nullable_to_non_nullable
as bool,newestFirst: null == newestFirst ? _self.newestFirst : newestFirst // ignore: cast_nullable_to_non_nullable
as bool,unplayedOnly: null == unplayedOnly ? _self.unplayedOnly : unplayedOnly // ignore: cast_nullable_to_non_nullable
as bool,searching: null == searching ? _self.searching : searching // ignore: cast_nullable_to_non_nullable
as bool,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as dynamic,stackTrace: freezed == stackTrace ? _self.stackTrace : stackTrace // ignore: cast_nullable_to_non_nullable
as StackTrace?,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// @dart=3.12

part of 'navbar.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NavbarAction _$NavbarActionFromJson(Map<String, dynamic> json) => NavbarAction(
  label: json['label'] as String,
  href: json['href'] as String,
  prominent: json['prominent'] as bool? ?? false,
);

Map<String, dynamic> _$NavbarActionToJson(NavbarAction instance) =>
    <String, dynamic>{
      'label': instance.label,
      'href': instance.href,
      'prominent': instance.prominent,
    };

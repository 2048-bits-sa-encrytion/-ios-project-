import 'package:flutter/material.dart';

import '../models/osint_models.dart';
import 'osint_icons.dart';

OsintTool _device1(String id, String name, String desc, String cat,
    IconData icon, {String summary = '', String? disclaimer}) {
  return OsintTool(
    id: id,
    name: name,
    description: desc,
    category: cat,
    icon: icon,
    type: OsintToolType.onDevice,
    endpoint: null,
    parameters: [
      ToolParameter(
        key: 'input',
        label: 'Phone Number',
        hint: 'Enter phone number (e.g. +1 555-123-4567)',
        inputType: ToolInputType.text,
        required: true,
        placeholder: '+15551234567',
      ),
    ],
    resultSummary: summary,
    isOnDevice: true,
    disclaimer: disclaimer,
  );
}

OsintTool _api1(String id, String name, String desc, String cat,
    IconData icon, String endpoint, {String summary = '', String? disclaimer}) {
  return OsintTool(
    id: id,
    name: name,
    description: desc,
    category: cat,
    icon: icon,
    type: OsintToolType.api,
    endpoint: endpoint,
    parameters: [
      ToolParameter(
        key: 'target',
        label: 'Target',
        hint: 'Enter phone number or country',
        inputType: ToolInputType.text,
        required: true,
        placeholder: '+15551234567',
      ),
    ],
    resultSummary: summary,
    isOnDevice: false,
    disclaimer: disclaimer,
  );
}

// ════════════════════════════════════════════════════════════════════════════
// CATEGORY: Phone
// ════════════════════════════════════════════════════════════════════════════

final List<OsintTool> phoneTools = [
  _device1(
    'phone_format_validation',
    'Phone Format Validation',
    'Validate phone number format and structure.',
    'phone',
    OsintIcons.phone,
    summary: 'Valid / invalid',
  ),
  _device1(
    'phone_country_detection',
    'Phone Country Detection',
    'Detect country from international dialing code.',
    'phone',
    OsintIcons.location,
    summary: 'Country',
  ),
  _device1(
    'phone_carrier_estimation',
    'Phone Carrier Estimation',
    'Estimate carrier from number prefix (where publicly known).',
    'phone',
    OsintIcons.network,
    summary: 'Carrier estimate',
    disclaimer:
        'Carrier estimation from prefix is approximate, not a live lookup.',
  ),
  _device1(
    'phone_line_type',
    'Phone Line Type',
    'Estimate whether a number is mobile, landline, or toll-free.',
    'phone',
    OsintIcons.phone,
    summary: 'Line type',
    disclaimer: 'Based on number plan prefixes; not guaranteed accurate.',
  ),
  _device1(
    'phone_region',
    'Phone Region',
    'Region or area code associated with a number.',
    'phone',
    OsintIcons.location,
    summary: 'Region',
  ),
  _device1(
    'phone_timezone',
    'Phone Timezone',
    'Timezone associated with a country/area code.',
    'phone',
    OsintIcons.clock,
    summary: 'Timezone',
  ),
  _device1(
    'phone_number_parser',
    'Phone Number Parser',
    'Parse a phone number into country code, area code, and subscriber parts.',
    'phone',
    OsintIcons.tools,
    summary: 'Parsed parts',
  ),
  _device1(
    'phone_to_international',
    'Phone to International',
    'Format a phone number in international (E.164) format.',
    'phone',
    OsintIcons.tools,
    summary: 'E.164 format',
  ),
  _device1(
    'phone_to_national',
    'Phone to National',
    'Format a phone number in national format.',
    'phone',
    OsintIcons.tools,
    summary: 'National format',
  ),
  _device1(
    'phone_to_e164',
    'Phone to E.164',
    'Convert a phone number to E.164 canonical format.',
    'phone',
    OsintIcons.tools,
    summary: 'E.164',
  ),
  _device1(
    'phone_validity_check',
    'Phone Validity Check',
    'Check whether a phone number is structurally valid.',
    'phone',
    OsintIcons.shield,
    summary: 'Validity',
  ),
  _device1(
    'phone_possible_numbers',
    'Phone Possible Numbers',
    'List possible number formats for a given region.',
    'phone',
    OsintIcons.tools,
    summary: 'Possible formats',
  ),
  _device1(
    'phone_geocoding',
    'Phone Geocoding',
    'Approximate geographic region from area code.',
    'phone',
    OsintIcons.location,
    summary: 'Approximate region',
    disclaimer: 'Area-code-based geocoding is approximate.',
  ),
  _device1(
    'phone_timezones',
    'Phone Timezones',
    'Timezones that a phone number could belong to.',
    'phone',
    OsintIcons.clock,
    summary: 'Timezones',
  ),
  _device1(
    'phone_country_code_list',
    'Phone Country Code List',
    'List of international dialing codes by country.',
    'phone',
    OsintIcons.location,
    summary: 'Country codes',
  ),
];

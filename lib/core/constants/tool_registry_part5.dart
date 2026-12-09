import 'package:flutter/material.dart';

import '../models/osint_models.dart';
import 'osint_icons.dart';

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
        label: 'Email / Domain',
        hint: 'Enter email address or domain',
        inputType: ToolInputType.text,
        required: true,
        placeholder: 'user@example.com',
      ),
    ],
    resultSummary: summary,
    isOnDevice: false,
    disclaimer: disclaimer,
  );
}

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
        label: 'Input',
        hint: 'Enter text to process',
        inputType: ToolInputType.multiline,
        required: true,
        placeholder: 'Paste text here...',
      ),
    ],
    resultSummary: summary,
    isOnDevice: true,
    disclaimer: disclaimer,
  );
}

// ════════════════════════════════════════════════════════════════════════════
// CATEGORY: Email
// ════════════════════════════════════════════════════════════════════════════

final List<OsintTool> emailTools = [
  _device1(
    'email_format_validation',
    'Email Format Validation',
    'Validate email syntax against RFC 5322 rules.',
    'email',
    OsintIcons.email,
    summary: 'Valid / invalid',
  ),
  _device1(
    'email_domain_extraction',
    'Email Domain Extraction',
    'Extract the domain part from an email address.',
    'email',
    OsintIcons.email,
    summary: 'Domain',
  ),
  _device1(
    'email_username_extraction',
    'Email Username Extraction',
    'Extract the local part (username) from an email address.',
    'email',
    OsintIcons.email,
    summary: 'Username',
  ),
  _api1(
    'disposable_domain_check',
    'Disposable Domain Check',
    'Check whether an email domain is a known disposable/temporary provider.',
    'email',
    OsintIcons.shield,
    'https://api.hackertarget.com/httpheaders/?q={target}',
    summary: 'Disposable?',
    disclaimer:
        'Checked against a built-in disposable-domain list and free sources.',
  ),
  _device1(
    'free_provider_check',
    'Free Provider Check',
    'Identify whether the domain is a free email provider (Gmail, Outlook, etc.).',
    'email',
    OsintIcons.email,
    summary: 'Provider type',
  ),
  _api1(
    'mx_lookup',
    'MX Lookup',
    'Mail exchange (MX) records for an email domain.',
    'email',
    OsintIcons.dns,
    'https://dns.google/resolve?name={target}&type=MX',
    summary: 'MX servers',
  ),
  _api1(
    'email_spf_record',
    'Email SPF Record',
    'SPF record for the email domain.',
    'email',
    OsintIcons.email,
    'https://dns.google/resolve?name={target}&type=TXT',
    summary: 'SPF',
  ),
  _api1(
    'email_dmarc_record',
    'Email DMARC Record',
    'DMARC record for the email domain.',
    'email',
    OsintIcons.email,
    'https://dns.google/resolve?name=_dmarc.{target}&type=TXT',
    summary: 'DMARC',
  ),
  _api1(
    'email_dkim_record',
    'Email DKIM Record',
    'DKIM public key record for the domain.',
    'email',
    OsintIcons.email,
    'https://dns.google/resolve?name=default._domainkey.{target}&type=TXT',
    summary: 'DKIM',
  ),
  _device1(
    'email_typo_check',
    'Email Typo Check',
    'Detect common typos in email domains (e.g. gmail.con vs gmail.com).',
    'email',
    OsintIcons.shield,
    summary: 'Typo risk',
  ),
  _device1(
    'common_provider_detection',
    'Common Provider Detection',
    'Recognize well-known email providers by domain.',
    'email',
    OsintIcons.email,
    summary: 'Provider',
  ),
  _device1(
    'gravatar_lookup',
    'Gravatar Lookup',
    'Check whether a Gravatar exists for an email hash.',
    'email',
    OsintIcons.person,
    summary: 'Gravatar',
    disclaimer: 'Computes the MD5 hash and constructs the Gravatar URL.',
  ),
  _device1(
    'email_to_domain',
    'Email to Domain',
    'Extract and display the domain from an email address.',
    'email',
    OsintIcons.email,
    summary: 'Domain',
  ),
  _device1(
    'email_structure_analysis',
    'Email Structure Analysis',
    'Analyze email structure: length, parts, special characters.',
    'email',
    OsintIcons.tools,
    summary: 'Structure',
  ),
  _device1(
    'email_length_check',
    'Email Length Check',
    'Check email address length and segment lengths.',
    'email',
    OsintIcons.tools,
    summary: 'Length',
  ),
  _device1(
    'email_special_chars',
    'Email Special Characters',
    'List special characters used in an email address.',
    'email',
    OsintIcons.tools,
    summary: 'Special chars',
  ),
  _device1(
    'email_username_suggestions',
    'Email Username Suggestions',
    'Generate username variants from an email address.',
    'email',
    OsintIcons.person,
    summary: 'Suggestions',
  ),
  _device1(
    'corporate_email_patterns',
    'Corporate Email Patterns',
    'Guess common corporate email formats from a domain and name.',
    'email',
    OsintIcons.email,
    summary: 'Patterns',
  ),
  _device1(
    'email_deliverability_hints',
    'Email Deliverability Hints',
    'Basic deliverability indicators from domain DNS records.',
    'email',
    OsintIcons.shield,
    summary: 'Hints',
  ),
];

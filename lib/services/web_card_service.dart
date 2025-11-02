import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/vcard_model.dart';

/// Service for generating web-based vCard pages
class WebCardService {
  /// Generate an HTML page for a vCard
  static Future<String> generateWebCard(VCard vcard) async {
    final html = _buildHTMLPage(vcard);

    // Save HTML to a file
    final directory = await getApplicationDocumentsDirectory();
    final fileName = 'vcard_${vcard.id}.html';
    final filePath = '${directory.path}/$fileName';
    final file = File(filePath);

    await file.writeAsString(html);

    return filePath;
  }

  /// Build the complete HTML page
  static String _buildHTMLPage(VCard vcard) {
    // Convert photo to base64 if available
    String? photoBase64;
    if (vcard.hasPhoto) {
      try {
        final file = File(vcard.photoPath!);
        if (file.existsSync()) {
          final bytes = file.readAsBytesSync();
          photoBase64 = base64Encode(bytes);
        }
      } catch (e) {
        // Skip photo if error
      }
    }

    return '''
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Digital business card for ${vcard.fullName}">
    <meta property="og:title" content="${vcard.fullName}">
    <meta property="og:description" content="${vcard.title ?? ''} ${vcard.organization != null ? 'at ${vcard.organization}' : ''}">
    <title>${vcard.fullName} - vCard</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }
        
        .container {
            max-width: 500px;
            width: 100%;
        }
        
        .card {
            background: white;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            overflow: hidden;
            animation: slideUp 0.5s ease-out;
        }
        
        @keyframes slideUp {
            from {
                opacity: 0;
                transform: translateY(30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .card-header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            padding: 40px 30px;
            text-align: center;
            color: white;
        }
        
        .avatar {
            width: 120px;
            height: 120px;
            border-radius: 50%;
            margin: 0 auto 20px;
            border: 4px solid rgba(255, 255, 255, 0.3);
            overflow: hidden;
            background: rgba(255, 255, 255, 0.2);
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .avatar-initials {
            font-size: 48px;
            font-weight: bold;
            color: white;
        }
        
        .name {
            font-size: 28px;
            font-weight: 700;
            margin-bottom: 8px;
        }
        
        .title {
            font-size: 16px;
            opacity: 0.95;
            margin-bottom: 4px;
        }
        
        .organization {
            font-size: 14px;
            opacity: 0.85;
        }
        
        .card-body {
            padding: 30px;
        }
        
        .info-item {
            display: flex;
            align-items: center;
            padding: 15px 0;
            border-bottom: 1px solid #f0f0f0;
        }
        
        .info-item:last-child {
            border-bottom: none;
        }
        
        .info-icon {
            width: 40px;
            height: 40px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-right: 15px;
            flex-shrink: 0;
        }
        
        .info-icon svg {
            width: 20px;
            height: 20px;
            fill: white;
        }
        
        .info-content {
            flex: 1;
        }
        
        .info-label {
            font-size: 12px;
            color: #666;
            margin-bottom: 2px;
        }
        
        .info-value {
            font-size: 15px;
            color: #333;
            word-break: break-word;
        }
        
        .info-value a {
            color: #667eea;
            text-decoration: none;
        }
        
        .info-value a:hover {
            text-decoration: underline;
        }
        
        .actions {
            padding: 20px 30px 30px;
            display: flex;
            gap: 10px;
        }
        
        .btn {
            flex: 1;
            padding: 14px 20px;
            border: none;
            border-radius: 10px;
            font-size: 15px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            text-decoration: none;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }
        
        .btn-primary {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        
        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(102, 126, 234, 0.4);
        }
        
        .btn-secondary {
            background: #f5f5f5;
            color: #333;
        }
        
        .btn-secondary:hover {
            background: #e8e8e8;
        }
        
        .footer {
            text-align: center;
            padding: 20px;
            color: white;
            font-size: 14px;
            opacity: 0.9;
        }
        
        .footer a {
            color: white;
            text-decoration: none;
            font-weight: 600;
        }
        
        @media (max-width: 600px) {
            .actions {
                flex-direction: column;
            }
            
            .name {
                font-size: 24px;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="card">
            <div class="card-header">
                <div class="avatar">
                    ${photoBase64 != null ? '<img src="data:image/jpeg;base64,$photoBase64" alt="${vcard.fullName}">' : '<div class="avatar-initials">${vcard.firstName[0].toUpperCase()}${vcard.lastName[0].toUpperCase()}</div>'}
                </div>
                <div class="name">${_escapeHtml(vcard.fullName)}</div>
                ${vcard.title != null ? '<div class="title">${_escapeHtml(vcard.title!)}</div>' : ''}
                ${vcard.organization != null ? '<div class="organization">${_escapeHtml(vcard.organization!)}</div>' : ''}
            </div>
            
            <div class="card-body">
                ${vcard.phoneNumber != null ? '''
                <div class="info-item">
                    <div class="info-icon">
                        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
                            <path d="M20.01 15.38c-1.23 0-2.42-.2-3.53-.56-.35-.12-.74-.03-1.01.24l-1.57 1.97c-2.83-1.35-5.48-3.9-6.89-6.83l1.95-1.66c.27-.28.35-.67.24-1.02-.37-1.11-.56-2.3-.56-3.53 0-.54-.45-.99-.99-.99H4.19C3.65 3 3 3.24 3 3.99 3 13.28 10.73 21 20.01 21c.71 0 .99-.63.99-1.18v-3.45c0-.54-.45-.99-.99-.99z"/>
                        </svg>
                    </div>
                    <div class="info-content">
                        <div class="info-label">Phone</div>
                        <div class="info-value"><a href="tel:${vcard.phoneNumber}">${_escapeHtml(vcard.phoneNumber!)}</a></div>
                    </div>
                </div>
                ''' : ''}
                
                ${vcard.email != null ? '''
                <div class="info-item">
                    <div class="info-icon">
                        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
                            <path d="M20 4H4c-1.1 0-1.99.9-1.99 2L2 18c0 1.1.9 2 2 2h16c1.1 0 2-.9 2-2V6c0-1.1-.9-2-2-2zm0 4l-8 5-8-5V6l8 5 8-5v2z"/>
                        </svg>
                    </div>
                    <div class="info-content">
                        <div class="info-label">Email</div>
                        <div class="info-value"><a href="mailto:${vcard.email}">${_escapeHtml(vcard.email!)}</a></div>
                    </div>
                </div>
                ''' : ''}
                
                ${vcard.website != null ? '''
                <div class="info-item">
                    <div class="info-icon">
                        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
                            <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-1 17.93c-3.95-.49-7-3.85-7-7.93 0-.62.08-1.21.21-1.79L9 15v1c0 1.1.9 2 2 2v1.93zm6.9-2.54c-.26-.81-1-1.39-1.9-1.39h-1v-3c0-.55-.45-1-1-1H8v-2h2c.55 0 1-.45 1-1V7h2c1.1 0 2-.9 2-2v-.41c2.93 1.19 5 4.06 5 7.41 0 2.08-.8 3.97-2.1 5.39z"/>
                        </svg>
                    </div>
                    <div class="info-content">
                        <div class="info-label">Website</div>
                        <div class="info-value"><a href="${vcard.website!.startsWith('http') ? vcard.website : 'https://${vcard.website}'}" target="_blank">${_escapeHtml(vcard.website!)}</a></div>
                    </div>
                </div>
                ''' : ''}
                
                ${vcard.address != null ? '''
                <div class="info-item">
                    <div class="info-icon">
                        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
                            <path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7zm0 9.5c-1.38 0-2.5-1.12-2.5-2.5s1.12-2.5 2.5-2.5 2.5 1.12 2.5 2.5-1.12 2.5-2.5 2.5z"/>
                        </svg>
                    </div>
                    <div class="info-content">
                        <div class="info-label">Address</div>
                        <div class="info-value">${_escapeHtml(vcard.address!)}</div>
                    </div>
                </div>
                ''' : ''}
                
                ${vcard.notes != null ? '''
                <div class="info-item">
                    <div class="info-icon">
                        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
                            <path d="M14 2H6c-1.1 0-1.99.9-1.99 2L4 20c0 1.1.89 2 1.99 2H18c1.1 0 2-.9 2-2V8l-6-6zm2 16H8v-2h8v2zm0-4H8v-2h8v2zm-3-5V3.5L18.5 9H13z"/>
                        </svg>
                    </div>
                    <div class="info-content">
                        <div class="info-label">Notes</div>
                        <div class="info-value">${_escapeHtml(vcard.notes!)}</div>
                    </div>
                </div>
                ''' : ''}
            </div>
            
            <div class="actions">
                <button class="btn btn-primary" onclick="downloadVCard()">
                    <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="white">
                        <path d="M19 9h-4V3H9v6H5l7 7 7-7zM5 18v2h14v-2H5z"/>
                    </svg>
                    Save Contact
                </button>
                <button class="btn btn-secondary" onclick="shareVCard()">
                    <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="currentColor">
                        <path d="M18 16.08c-.76 0-1.44.3-1.96.77L8.91 12.7c.05-.23.09-.46.09-.7s-.04-.47-.09-.7l7.05-4.11c.54.5 1.25.81 2.04.81 1.66 0 3-1.34 3-3s-1.34-3-3-3-3 1.34-3 3c0 .24.04.47.09.7L8.04 9.81C7.5 9.31 6.79 9 6 9c-1.66 0-3 1.34-3 3s1.34 3 3 3c.79 0 1.5-.31 2.04-.81l7.12 4.16c-.05.21-.08.43-.08.65 0 1.61 1.31 2.92 2.92 2.92 1.61 0 2.92-1.31 2.92-2.92s-1.31-2.92-2.92-2.92z"/>
                    </svg>
                    Share
                </button>
            </div>
        </div>
        
        <div class="footer">
            Created with <strong>vCard Generator</strong>
        </div>
    </div>
    
    <script>
        const vcardData = `${vcard.toVCF().replaceAll('`', '\\`')}`;
        
        function downloadVCard() {
            const blob = new Blob([vcardData], { type: 'text/vcard' });
            const url = window.URL.createObjectURL(blob);
            const a = document.createElement('a');
            a.href = url;
            a.download = '${vcard.fullName.replaceAll(' ', '_')}.vcf';
            document.body.appendChild(a);
            a.click();
            document.body.removeChild(a);
            window.URL.revokeObjectURL(url);
        }
        
        function shareVCard() {
            if (navigator.share) {
                const blob = new Blob([vcardData], { type: 'text/vcard' });
                const file = new File([blob], '${vcard.fullName.replaceAll(' ', '_')}.vcf', { type: 'text/vcard' });
                
                navigator.share({
                    title: 'Contact: ${vcard.fullName}',
                    text: 'Save my contact information',
                    files: [file]
                }).catch(err => {
                    console.log('Error sharing:', err);
                    downloadVCard();
                });
            } else {
                downloadVCard();
            }
        }
    </script>
</body>
</html>
''';
  }

  /// Escape HTML special characters
  static String _escapeHtml(String text) {
    return text
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#39;');
  }

  /// Generate a shareable text with HTML file
  static Future<String> generateShareableLink(VCard vcard) async {
    final htmlPath = await generateWebCard(vcard);

    // In production, upload to a web server and return the URL
    // For now, return a message with instructions
    return '''
📇 ${vcard.fullName}
${vcard.title != null ? '${vcard.title}\n' : ''}${vcard.organization != null ? '${vcard.organization}\n' : ''}
${vcard.phoneNumber != null ? '📱 ${vcard.phoneNumber}\n' : ''}${vcard.email != null ? '📧 ${vcard.email}\n' : ''}
💾 Save my contact: [Web card attached]
''';
  }
}

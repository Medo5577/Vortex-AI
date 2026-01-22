// ═══════════════════════════════════════════════════════════════════════════
// VORTEX AI v8.0 - Ultimate Edition (Fixed)
// ═══════════════════════════════════════════════════════════════════════════

import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' as intl;
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await VortexStorage.init();
  
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF05070F),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  
  runApp(const VortexApp());
}

// ═══════════════════════════════════════════════════════════════════════════
// 1. DESIGN SYSTEM
// ═══════════════════════════════════════════════════════════════════════════

class VortexTheme {
  static const Color bgPrimary = Color(0xFF05070F);
  static const Color bgSecondary = Color(0xFF0A0E1A);
  static const Color bgTertiary = Color(0xFF101628);
  static const Color bgCard = Color(0xFF0F1422);
  static const Color bgElevated = Color(0xFF151A2E);
  
  static const Color accent = Color(0xFF8B5CF6);
  static const Color accentLight = Color(0xFFA78BFA);
  static const Color accentDark = Color(0xFF6D28D9);
  static const Color secondary = Color(0xFF06B6D4);
  static const Color tertiary = Color(0xFFEC4899);
  
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  
  static const Color premium = Color(0xFFFFD700);
  static const Color vortexFlash = Color(0xFFFF6B35);
  static const Color neon = Color(0xFF00FF88);
  
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [accent, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient premiumGradient = LinearGradient(
    colors: [Color(0xFFFFD700), Color(0xFFFF8C00), Color(0xFFFF6347)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient vortexGradient = LinearGradient(
    colors: [vortexFlash, Color(0xFFFF2D55), tertiary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient darkGradient = LinearGradient(
    colors: [bgPrimary, bgSecondary],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  static List<BoxShadow> glowShadow(Color color) => [
    BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 20, spreadRadius: 2),
    BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 40, spreadRadius: 4),
  ];
  
  static List<BoxShadow> softShadow = [
    BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4)),
  ];
  
  static const TextStyle h1 = TextStyle(fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.5);
  static const TextStyle h2 = TextStyle(fontSize: 24, fontWeight: FontWeight.w700);
  static const TextStyle h3 = TextStyle(fontSize: 20, fontWeight: FontWeight.w600);
  static const TextStyle body = TextStyle(fontSize: 15, fontWeight: FontWeight.w400, height: 1.6);
  static const TextStyle caption = TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey);
  
  static BorderRadius radiusSmall = BorderRadius.circular(8);
  static BorderRadius radiusMedium = BorderRadius.circular(12);
  static BorderRadius radiusLarge = BorderRadius.circular(20);
  static BorderRadius radiusXL = BorderRadius.circular(28);
}

// ═══════════════════════════════════════════════════════════════════════════
// 2. STORAGE SYSTEM
// ═══════════════════════════════════════════════════════════════════════════

class VortexStorage {
  static late SharedPreferences _prefs;
  static const String _sessionsKey = 'vortex_sessions_v2';
  static const String _settingsKey = 'vortex_settings';
  static const String _statsKey = 'vortex_stats';
  
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }
  
  static Future<void> saveSessions(List<ChatSession> sessions) async {
    final data = sessions.map((s) => s.toJson()).toList();
    await _prefs.setString(_sessionsKey, jsonEncode(data));
  }
  
  static List<ChatSession> loadSessions() {
    final data = _prefs.getString(_sessionsKey);
    if (data == null) return [];
    try {
      final list = jsonDecode(data) as List;
      return list.map((e) => ChatSession.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }
  
  static Future<void> saveSetting(String key, dynamic value) async {
    final settings = getSettings();
    settings[key] = value;
    await _prefs.setString(_settingsKey, jsonEncode(settings));
  }
  
  static Map<String, dynamic> getSettings() {
    final data = _prefs.getString(_settingsKey);
    if (data == null) return {};
    return jsonDecode(data);
  }
  
  static Future<void> incrementStat(String key, [int amount = 1]) async {
    final stats = getStats();
    stats[key] = (stats[key] ?? 0) + amount;
    await _prefs.setString(_statsKey, jsonEncode(stats));
  }
  
  static Map<String, dynamic> getStats() {
    final data = _prefs.getString(_statsKey);
    if (data == null) return {'messages': 0, 'tokens': 0, 'sessions': 0};
    return jsonDecode(data);
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// 3. AI MODELS
// ═══════════════════════════════════════════════════════════════════════════

enum ModelCategory { vortex, reasoning, coding, creative, fast, premium }

class AIModel {
  final String id;
  final String name;
  final String shortName;
  final String provider;
  final String description;
  final String contextWindow;
  final Color primaryColor;
  final Color secondaryColor;
  final IconData icon;
  final ModelCategory category;
  final bool isFree;
  final bool isPremium;
  final bool isVortex;
  final double priceUSD;
  final int priority;
  final List<String> strengths;
  final double reliabilityScore;
  
  const AIModel({
    required this.id,
    required this.name,
    required this.shortName,
    required this.provider,
    required this.description,
    required this.contextWindow,
    required this.primaryColor,
    required this.secondaryColor,
    required this.icon,
    required this.category,
    this.isFree = false,
    this.isPremium = false,
    this.isVortex = false,
    this.priceUSD = 0,
    this.priority = 50,
    this.strengths = const [],
    this.reliabilityScore = 0.8,
  });
  
  LinearGradient get gradient => LinearGradient(
    colors: [primaryColor, secondaryColor],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  double get finalPriceEGP => priceUSD * 1.4 * 50;
}

class ModelRegistry {
  static const List<AIModel> all = [
    // ═══ VORTEX SPECIAL ═══
    AIModel(
      id: 'vortex-quantum',
      name: 'VORTEX QUANTUM',
      shortName: 'Quantum',
      provider: 'Vortex Engine',
      description: 'محرك كمي يختار أفضل نموذج تلقائياً بذكاء فائق',
      contextWindow: '∞',
      primaryColor: Color(0xFFFF6B35),
      secondaryColor: Color(0xFFFF2D55),
      icon: Icons.blur_on,
      category: ModelCategory.vortex,
      isFree: true,
      isVortex: true,
      priority: 100,
      strengths: ['auto-routing', 'failover', 'optimization'],
      reliabilityScore: 0.99,
    ),
    
    // ═══ REASONING MODELS ═══
    AIModel(
      id: 'deepseek/deepseek-r1:free',
      name: 'DeepSeek R1',
      shortName: 'R1',
      provider: 'DeepSeek',
      description: 'نموذج تفكير عميق مع chain-of-thought',
      contextWindow: '128K',
      primaryColor: Color(0xFF4F46E5),
      secondaryColor: Color(0xFF7C3AED),
      icon: Icons.psychology,
      category: ModelCategory.reasoning,
      isFree: true,
      priority: 95,
      strengths: ['reasoning', 'math', 'analysis', 'logic'],
      reliabilityScore: 0.92,
    ),
    AIModel(
      id: 'qwen/qwq-32b:free',
      name: 'QwQ 32B',
      shortName: 'QwQ',
      provider: 'Qwen',
      description: 'تفكير منطقي متقدم بـ 32 مليار معامل',
      contextWindow: '32K',
      primaryColor: Color(0xFF059669),
      secondaryColor: Color(0xFF10B981),
      icon: Icons.lightbulb,
      category: ModelCategory.reasoning,
      isFree: true,
      priority: 88,
      strengths: ['reasoning', 'problem-solving'],
      reliabilityScore: 0.85,
    ),
    
    // ═══ FAST MODELS ═══
    AIModel(
      id: 'google/gemini-2.0-flash-exp:free',
      name: 'Gemini 2.0 Flash',
      shortName: 'Gemini',
      provider: 'Google',
      description: 'أسرع نموذج مع سياق مليون توكن',
      contextWindow: '1M',
      primaryColor: Color(0xFF4285F4),
      secondaryColor: Color(0xFF34A853),
      icon: Icons.flash_on,
      category: ModelCategory.fast,
      isFree: true,
      priority: 92,
      strengths: ['speed', 'general', 'long-context'],
      reliabilityScore: 0.90,
    ),
    AIModel(
      id: 'meta-llama/llama-3.3-70b-instruct:free',
      name: 'Llama 3.3 70B',
      shortName: 'Llama',
      provider: 'Meta',
      description: 'أقوى نموذج مفتوح المصدر',
      contextWindow: '128K',
      primaryColor: Color(0xFF0668E1),
      secondaryColor: Color(0xFF00C6FF),
      icon: Icons.pets,
      category: ModelCategory.fast,
      isFree: true,
      priority: 90,
      strengths: ['general', 'instruction-following', 'arabic'],
      reliabilityScore: 0.88,
    ),
    
    // ═══ CODING MODELS ═══
    AIModel(
      id: 'qwen/qwen-2.5-coder-32b-instruct:free',
      name: 'Qwen Coder 32B',
      shortName: 'Qwen Code',
      provider: 'Qwen',
      description: 'متخصص في البرمجة بكل اللغات',
      contextWindow: '128K',
      primaryColor: Color(0xFF7C3AED),
      secondaryColor: Color(0xFFA855F7),
      icon: Icons.code,
      category: ModelCategory.coding,
      isFree: true,
      priority: 93,
      strengths: ['coding', 'debugging', 'algorithms'],
      reliabilityScore: 0.91,
    ),
    AIModel(
      id: 'deepseek/deepseek-coder:free',
      name: 'DeepSeek Coder',
      shortName: 'DS Code',
      provider: 'DeepSeek',
      description: 'تحليل وكتابة الأكواد المعقدة',
      contextWindow: '64K',
      primaryColor: Color(0xFF06B6D4),
      secondaryColor: Color(0xFF22D3EE),
      icon: Icons.terminal,
      category: ModelCategory.coding,
      isFree: true,
      priority: 87,
      strengths: ['coding', 'review'],
      reliabilityScore: 0.86,
    ),
    
    // ═══ CREATIVE MODELS ═══
    AIModel(
      id: 'google/gemma-3-27b-it:free',
      name: 'Gemma 3 27B',
      shortName: 'Gemma',
      provider: 'Google',
      description: 'إبداعي للقصص والمحتوى',
      contextWindow: '128K',
      primaryColor: Color(0xFFEC4899),
      secondaryColor: Color(0xFFF472B6),
      icon: Icons.auto_awesome,
      category: ModelCategory.creative,
      isFree: true,
      priority: 85,
      strengths: ['creative', 'writing', 'stories'],
      reliabilityScore: 0.84,
    ),
    AIModel(
      id: 'mistralai/mistral-small-3.1-24b-instruct:free',
      name: 'Mistral Small 3.1',
      shortName: 'Mistral',
      provider: 'Mistral AI',
      description: 'نموذج متوازن للمهام المتنوعة',
      contextWindow: '96K',
      primaryColor: Color(0xFFF59E0B),
      secondaryColor: Color(0xFFFBBF24),
      icon: Icons.air,
      category: ModelCategory.creative,
      isFree: true,
      priority: 83,
      strengths: ['general', 'creative'],
      reliabilityScore: 0.82,
    ),
    
    // ═══ PREMIUM MODELS ═══
    AIModel(
      id: 'anthropic/claude-3.5-sonnet',
      name: 'Claude 3.5 Sonnet',
      shortName: 'Claude',
      provider: 'Anthropic',
      description: 'أذكى نموذج للتحليل العميق',
      contextWindow: '200K',
      primaryColor: Color(0xFFD97757),
      secondaryColor: Color(0xFFE9967A),
      icon: Icons.psychology_alt,
      category: ModelCategory.premium,
      isPremium: true,
      priceUSD: 20,
      priority: 98,
      strengths: ['analysis', 'writing', 'reasoning'],
      reliabilityScore: 0.96,
    ),
    AIModel(
      id: 'openai/gpt-4o',
      name: 'GPT-4o',
      shortName: 'GPT-4o',
      provider: 'OpenAI',
      description: 'نموذج OpenAI متعدد الوسائط',
      contextWindow: '128K',
      primaryColor: Color(0xFF10A37F),
      secondaryColor: Color(0xFF1A7F64),
      icon: Icons.smart_toy,
      category: ModelCategory.premium,
      isPremium: true,
      priceUSD: 25,
      priority: 97,
      strengths: ['multimodal', 'general', 'coding'],
      reliabilityScore: 0.95,
    ),
    AIModel(
      id: 'google/gemini-2.0-pro',
      name: 'Gemini 2.0 Pro',
      shortName: 'Gemini Pro',
      provider: 'Google',
      description: 'أقوى نموذج من جوجل',
      contextWindow: '2M',
      primaryColor: Color(0xFF4285F4),
      secondaryColor: Color(0xFFFBBC05),
      icon: Icons.diamond,
      category: ModelCategory.premium,
      isPremium: true,
      priceUSD: 30,
      priority: 96,
      strengths: ['reasoning', 'long-context', 'multimodal'],
      reliabilityScore: 0.94,
    ),
  ];
  
  static AIModel getById(String id) => all.firstWhere(
    (m) => m.id == id,
    orElse: () => all[0],
  );
  
  static List<AIModel> getByCategory(ModelCategory cat) => 
    all.where((m) => m.category == cat).toList();
  
  static List<AIModel> get freeModels => 
    all.where((m) => m.isFree && !m.isVortex).toList();
  
  static List<AIModel> get premiumModels => 
    all.where((m) => m.isPremium).toList();
}

// ═══════════════════════════════════════════════════════════════════════════
// 4. INTELLIGENT ROUTING
// ═══════════════════════════════════════════════════════════════════════════

class QueryAnalyzer {
  static QueryType analyze(String query) {
    final lower = query.toLowerCase();
    
    final codePatterns = [
      'code', 'كود', 'برمج', 'function', 'class', 'error', 'bug', 'debug',
      'api', 'database', 'sql', 'html', 'css', 'javascript', 'python',
      'flutter', 'dart', 'react', 'node', 'algorithm', 'خوارزم', 'برنامج'
    ];
    
    final reasoningPatterns = [
      'لماذا', 'كيف', 'اشرح', 'حلل', 'قارن', 'why', 'how', 'explain',
      'analyze', 'compare', 'فكر', 'استنتج', 'math', 'رياضي', 'حساب',
      'معادلة', 'equation', 'prove', 'برهن', 'logic', 'منطق'
    ];
    
    final creativePatterns = [
      'قصة', 'story', 'اكتب', 'write', 'شعر', 'poem', 'رسالة', 'letter',
      'خيال', 'imagine', 'ابتكر', 'create', 'سيناريو', 'حوار', 'dialogue',
      'وصف', 'describe', 'أدب', 'فن'
    ];
    
    final quickPatterns = [
      'ما هو', 'what is', 'من هو', 'who is', 'متى', 'when', 'أين', 'where',
      'كم', 'how many', 'عرف', 'define', 'ترجم', 'translate'
    ];
    
    int codeScore = _countMatches(lower, codePatterns);
    int reasonScore = _countMatches(lower, reasoningPatterns);
    int creativeScore = _countMatches(lower, creativePatterns);
    int quickScore = _countMatches(lower, quickPatterns);
    
    if (codeScore > 0 && codeScore >= reasonScore && codeScore >= creativeScore) {
      return QueryType.coding;
    } else if (reasonScore > 1 || (reasonScore > 0 && query.length > 100)) {
      return QueryType.reasoning;
    } else if (creativeScore > 0) {
      return QueryType.creative;
    } else if (quickScore > 0 || query.length < 50) {
      return QueryType.quick;
    }
    
    return QueryType.general;
  }
  
  static int _countMatches(String text, List<String> patterns) {
    int count = 0;
    for (var p in patterns) {
      if (text.contains(p)) {
        count++;
      }
    }
    return count;
  }
  
  static double calculateComplexity(String query) {
    double score = 0;
    
    if (query.length > 500) {
      score += 0.3;
    } else if (query.length > 200) {
      score += 0.2;
    } else if (query.length > 100) {
      score += 0.1;
    }
    
    int questions = '?؟'.split('').fold(0, (sum, char) => 
      sum + char.allMatches(query).length);
    score += questions * 0.1;
    
    final technicalWords = ['algorithm', 'optimize', 'architecture', 'system', 'design'];
    for (var word in technicalWords) {
      if (query.toLowerCase().contains(word)) {
        score += 0.05;
      }
    }
    
    return score.clamp(0.0, 1.0);
  }
}

enum QueryType { coding, reasoning, creative, quick, general }

class IntelligentRouter {
  final Map<String, ModelHealth> _healthCache = {};
  
  List<AIModel> selectOptimalModels(String query) {
    final queryType = QueryAnalyzer.analyze(query);
    
    List<AIModel> candidates = [];
    
    switch (queryType) {
      case QueryType.coding:
        candidates = _getModelsForCoding();
        break;
      case QueryType.reasoning:
        candidates = _getModelsForReasoning();
        break;
      case QueryType.creative:
        candidates = _getModelsForCreative();
        break;
      case QueryType.quick:
        candidates = _getModelsForQuick();
        break;
      case QueryType.general:
        candidates = _getModelsForGeneral();
        break;
    }
    
    candidates.sort((a, b) {
      final healthA = _healthCache[a.id]?.score ?? 0.8;
      final healthB = _healthCache[b.id]?.score ?? 0.8;
      final scoreA = healthA * a.reliabilityScore * a.priority;
      final scoreB = healthB * b.reliabilityScore * b.priority;
      return scoreB.compareTo(scoreA);
    });
    
    return candidates;
  }
  
  List<AIModel> _getModelsForCoding() {
    return ModelRegistry.freeModels.where((m) => 
      m.category == ModelCategory.coding || 
      m.strengths.contains('coding')
    ).toList()
      ..addAll(ModelRegistry.freeModels.where((m) => m.category == ModelCategory.fast));
  }
  
  List<AIModel> _getModelsForReasoning() {
    return ModelRegistry.freeModels.where((m) => 
      m.category == ModelCategory.reasoning || 
      m.strengths.any((s) => ['reasoning', 'math', 'logic'].contains(s))
    ).toList()
      ..addAll(ModelRegistry.freeModels.where((m) => m.category == ModelCategory.fast));
  }
  
  List<AIModel> _getModelsForCreative() {
    return ModelRegistry.freeModels.where((m) => 
      m.category == ModelCategory.creative || 
      m.strengths.any((s) => ['creative', 'writing'].contains(s))
    ).toList()
      ..addAll(ModelRegistry.freeModels.where((m) => m.category == ModelCategory.fast));
  }
  
  List<AIModel> _getModelsForQuick() {
    return ModelRegistry.freeModels.where((m) => 
      m.category == ModelCategory.fast
    ).toList()
      ..addAll(ModelRegistry.freeModels.where((m) => m.category != ModelCategory.fast));
  }
  
  List<AIModel> _getModelsForGeneral() {
    final models = ModelRegistry.freeModels.toList();
    models.sort((a, b) => b.priority.compareTo(a.priority));
    return models;
  }
  
  void updateHealth(String modelId, bool success, int latencyMs) {
    final current = _healthCache[modelId] ?? ModelHealth();
    _healthCache[modelId] = current.update(success, latencyMs);
  }
}

class ModelHealth {
  final double score;
  final int successCount;
  final int failCount;
  final int avgLatency;
  final DateTime lastUpdate;
  
  ModelHealth({
    this.score = 0.8,
    this.successCount = 0,
    this.failCount = 0,
    this.avgLatency = 0,
    DateTime? lastUpdate,
  }) : lastUpdate = lastUpdate ?? DateTime.now();
  
  ModelHealth update(bool success, int latencyMs) {
    final newSuccess = success ? successCount + 1 : successCount;
    final newFail = success ? failCount : failCount + 1;
    final total = newSuccess + newFail;
    final newScore = total > 0 ? newSuccess / total : 0.8;
    final newLatency = total > 0 ? ((avgLatency * (total - 1)) + latencyMs) ~/ total : latencyMs;
    
    return ModelHealth(
      score: newScore,
      successCount: newSuccess,
      failCount: newFail,
      avgLatency: newLatency,
      lastUpdate: DateTime.now(),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// 5. AI SERVICE
// ═══════════════════════════════════════════════════════════════════════════

class VortexAIService {
  static const String _apiKey = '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';
  static const String _baseUrl = 'https://openrouter.ai/api/v1/chat/completions';
  
  final IntelligentRouter _router = IntelligentRouter();
  final StreamController<StreamEvent> _streamController = StreamController.broadcast();
  
  Stream<StreamEvent> get eventStream => _streamController.stream;
  
  Future<AIResponse> sendMessage({
    required String modelId,
    required List<Message> history,
    required String message,
    bool enableStreaming = true,
  }) async {
    final startTime = DateTime.now();
    
    final messages = _buildMessages(history, message);
    
    if (modelId == 'vortex-quantum') {
      return _executeVortexQuantum(messages, message, startTime);
    }
    
    return _executeRequest(modelId, messages, startTime, enableStreaming);
  }
  
  List<Map<String, dynamic>> _buildMessages(List<Message> history, String newMessage) {
    return [
      {
        'role': 'system',
        'content': '''أنت VORTEX AI، مساعد ذكي متطور.

## قواعد الرد:
1. أجب بالعربية الفصحى الواضحة
2. كن دقيقاً ومفيداً وموجزاً
3. استخدم الإيموجي باعتدال للتوضيح
4. نسق الكود داخل بلوكات مناسبة
5. قدم أمثلة عملية عند الحاجة

## عند كتابة الكود:
- استخدم تعليقات توضيحية
- اشرح المنطق المستخدم
- قدم أفضل الممارسات'''
      },
      ...history.take(20).map((m) => {'role': m.role, 'content': m.content}),
      {'role': 'user', 'content': newMessage},
    ];
  }
  
  Future<AIResponse> _executeVortexQuantum(
    List<Map<String, dynamic>> messages,
    String query,
    DateTime startTime,
  ) async {
    final candidates = _router.selectOptimalModels(query);
    
    _streamController.add(StreamEvent.status('🔮 تحليل الاستعلام...'));
    
    for (int i = 0; i < candidates.length; i++) {
      final model = candidates[i];
      
      _streamController.add(StreamEvent.status('⚡ جاري المحاولة: ${model.shortName}'));
      
      try {
        final response = await _executeRequest(model.id, messages, startTime, true);
        
        if (response.success) {
          _router.updateHealth(model.id, true, response.latencyMs);
          return AIResponse(
            content: response.content,
            modelUsed: model.id,
            modelName: model.name,
            success: true,
            latencyMs: response.latencyMs,
            tokensUsed: response.tokensUsed,
          );
        }
      } catch (e) {
        _router.updateHealth(model.id, false, 0);
        debugPrint('Vortex: ${model.id} failed - trying next...');
      }
    }
    
    return AIResponse(
      content: '⚠️ جميع السيرفرات مشغولة حالياً. يرجى المحاولة بعد لحظات.',
      modelUsed: 'vortex-quantum',
      modelName: 'VORTEX QUANTUM',
      success: false,
      latencyMs: DateTime.now().difference(startTime).inMilliseconds,
    );
  }
  
  Future<AIResponse> _executeRequest(
    String modelId,
    List<Map<String, dynamic>> messages,
    DateTime startTime,
    bool streaming,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json; charset=utf-8',
          'HTTP-Referer': 'https://vortex-ai.app',
          'X-Title': 'Vortex AI Ultra',
        },
        body: jsonEncode({
          'model': modelId,
          'messages': messages,
          'temperature': 0.7,
          'max_tokens': 4096,
          'stream': false,
        }),
      ).timeout(const Duration(seconds: 60));
      
      final latency = DateTime.now().difference(startTime).inMilliseconds;
      
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final content = data['choices']?[0]?['message']?['content'] ?? '';
        final tokens = data['usage']?['total_tokens'] ?? 0;
        
        if (content.isNotEmpty) {
          return AIResponse(
            content: content,
            modelUsed: modelId,
            modelName: ModelRegistry.getById(modelId).name,
            success: true,
            latencyMs: latency,
            tokensUsed: tokens,
          );
        }
      }
      
      throw Exception('Empty response: ${response.statusCode}');
    } catch (e) {
      rethrow;
    }
  }
  
  void dispose() {
    _streamController.close();
  }
}

class AIResponse {
  final String content;
  final String modelUsed;
  final String modelName;
  final bool success;
  final int latencyMs;
  final int tokensUsed;
  
  AIResponse({
    required this.content,
    required this.modelUsed,
    required this.modelName,
    required this.success,
    required this.latencyMs,
    this.tokensUsed = 0,
  });
}

class StreamEvent {
  final StreamEventType type;
  final String data;
  
  StreamEvent(this.type, this.data);
  
  factory StreamEvent.status(String msg) => StreamEvent(StreamEventType.status, msg);
  factory StreamEvent.content(String text) => StreamEvent(StreamEventType.content, text);
  factory StreamEvent.done() => StreamEvent(StreamEventType.done, '');
}

enum StreamEventType { status, content, done }

// ═══════════════════════════════════════════════════════════════════════════
// 6. DATA MODELS - تم تعديل Message لإزالة final
// ═══════════════════════════════════════════════════════════════════════════

class Message {
  final String id;
  final String role;
  String content;
  final int timestamp;
  String? modelId;        // ← تم إزالة final
  String? modelName;
  int? latencyMs;         // ← تم إزالة final
  int? tokens;            // ← تم إزالة final
  bool isStreaming;
  String? streamStatus;
  
  Message({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
    this.modelId,
    this.modelName,
    this.latencyMs,
    this.tokens,
    this.isStreaming = false,
    this.streamStatus,
  });
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'role': role,
    'content': content,
    'timestamp': timestamp,
    'modelId': modelId,
    'modelName': modelName,
    'latencyMs': latencyMs,
    'tokens': tokens,
  };
  
  factory Message.fromJson(Map<String, dynamic> json) => Message(
    id: json['id'],
    role: json['role'],
    content: json['content'],
    timestamp: json['timestamp'],
    modelId: json['modelId'],
    modelName: json['modelName'],
    latencyMs: json['latencyMs'],
    tokens: json['tokens'],
  );
}

class ChatSession {
  final String id;
  String title;
  List<Message> messages;
  final int createdAt;
  int updatedAt;
  String? pinnedModelId;
  
  ChatSession({
    required this.id,
    required this.title,
    required this.messages,
    required this.createdAt,
    int? updatedAt,
    this.pinnedModelId,
  }) : updatedAt = updatedAt ?? createdAt;
  
  int get messageCount => messages.length;
  int get totalTokens => messages.fold(0, (sum, m) => sum + (m.tokens ?? 0));
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'messages': messages.map((m) => m.toJson()).toList(),
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    'pinnedModelId': pinnedModelId,
  };
  
  factory ChatSession.fromJson(Map<String, dynamic> json) => ChatSession(
    id: json['id'],
    title: json['title'],
    messages: (json['messages'] as List).map((m) => Message.fromJson(m)).toList(),
    createdAt: json['createdAt'],
    updatedAt: json['updatedAt'],
    pinnedModelId: json['pinnedModelId'],
  );
}

// ═══════════════════════════════════════════════════════════════════════════
// 7. USER STATE
// ═══════════════════════════════════════════════════════════════════════════

class UserState {
  static bool isLoggedIn = false;
  static bool isSubscriptionActive = false;
  static List<String> unlockedModelIds = [];
  static String? email;
  static DateTime? subscriptionExpiry;
  
  static bool canUseModel(AIModel model) {
    if (model.isFree || model.isVortex) return true;
    if (isSubscriptionActive && unlockedModelIds.contains(model.id)) return true;
    return false;
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// 8. MAIN APP - تم تصحيح CardTheme
// ═══════════════════════════════════════════════════════════════════════════

class VortexApp extends StatelessWidget {
  const VortexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VORTEX AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: VortexTheme.bgPrimary,
        fontFamily: 'SF Pro Display',
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: VortexTheme.accent,
          secondary: VortexTheme.secondary,
          surface: VortexTheme.bgSecondary,
          error: VortexTheme.error,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
        ),
        // ✅ تم التصحيح: CardThemeData بدلاً من CardTheme
        cardTheme: CardThemeData(
          color: VortexTheme.bgCard,
          shape: RoundedRectangleBorder(borderRadius: VortexTheme.radiusMedium),
          elevation: 0,
        ),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child!,
      ),
      home: const HomeScreen(),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// 9. HOME SCREEN
// ═══════════════════════════════════════════════════════════════════════════

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final FocusNode _focusNode = FocusNode();
  
  List<ChatSession> _sessions = [];
  String? _currentSessionId;
  String _selectedModelId = 'vortex-quantum';
  bool _isGenerating = false;
  String? _currentStatus;
  
  final VortexAIService _aiService = VortexAIService();
  
  late AnimationController _pulseController;
  late AnimationController _glowController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _loadData();
    _setupStreamListener();
  }
  
  void _initAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    _glowAnimation = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }
  
  void _loadData() {
    setState(() {
      _sessions = VortexStorage.loadSessions();
      if (_sessions.isEmpty) {
        _createNewChat();
      } else {
        _currentSessionId = _sessions.first.id;
      }
    });
  }
  
  void _setupStreamListener() {
    _aiService.eventStream.listen((event) {
      if (event.type == StreamEventType.status) {
        setState(() => _currentStatus = event.data);
      }
    });
  }
  
  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    _pulseController.dispose();
    _glowController.dispose();
    _aiService.dispose();
    super.dispose();
  }
  
  AIModel get _selectedModel => ModelRegistry.getById(_selectedModelId);
  ChatSession? get _currentSession {
    if (_currentSessionId == null) return null;
    try {
      return _sessions.firstWhere((s) => s.id == _currentSessionId);
    } catch (_) {
      return null;
    }
  }
  
  void _createNewChat() {
    final session = ChatSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'محادثة جديدة',
      messages: [],
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    
    setState(() {
      _sessions.insert(0, session);
      _currentSessionId = session.id;
      _inputController.clear();
      _isGenerating = false;
    });
    
    VortexStorage.saveSessions(_sessions);
    VortexStorage.incrementStat('sessions');
    
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.pop(context);
    }
  }
  
  void _selectSession(String id) {
    setState(() {
      _currentSessionId = id;
      _isGenerating = false;
    });
    Navigator.pop(context);
  }
  
  void _deleteSession(String id) {
    setState(() {
      _sessions.removeWhere((s) => s.id == id);
      if (_currentSessionId == id) {
        _currentSessionId = _sessions.isNotEmpty ? _sessions.first.id : null;
      }
    });
    VortexStorage.saveSessions(_sessions);
  }
  
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }
  
  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _isGenerating || _currentSession == null) return;
    
    if (!UserState.canUseModel(_selectedModel)) {
      _showUpgradeDialog();
      return;
    }
    
    _inputController.clear();
    _focusNode.unfocus();
    setState(() {
      _isGenerating = true;
      _currentStatus = null;
    });
    
    final userMessage = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      role: 'user',
      content: text,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
    
    setState(() {
      _currentSession!.messages.add(userMessage);
      if (_currentSession!.messages.length == 1) {
        _currentSession!.title = text.length > 30 
          ? '${text.substring(0, 30)}...' 
          : text;
      }
    });
    _scrollToBottom();
    
    final assistantMessage = Message(
      id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
      role: 'assistant',
      content: '',
      timestamp: DateTime.now().millisecondsSinceEpoch + 1,
      modelId: _selectedModelId,
      isStreaming: true,
    );
    
    setState(() {
      _currentSession!.messages.add(assistantMessage);
    });
    _scrollToBottom();
    
    try {
      final history = _currentSession!.messages
        .where((m) => m.id != assistantMessage.id && !m.isStreaming)
        .toList();
      
      final response = await _aiService.sendMessage(
        modelId: _selectedModelId,
        history: history,
        message: text,
      );
      
      if (mounted) {
        setState(() {
          assistantMessage.content = response.content;
          assistantMessage.modelId = response.modelUsed;
          assistantMessage.isStreaming = false;
          assistantMessage.latencyMs = response.latencyMs;
          assistantMessage.tokens = response.tokensUsed;
          _currentSession!.updatedAt = DateTime.now().millisecondsSinceEpoch;
        });
        
        VortexStorage.saveSessions(_sessions);
        VortexStorage.incrementStat('messages');
        VortexStorage.incrementStat('tokens', response.tokensUsed);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          assistantMessage.content = '❌ حدث خطأ: ${e.toString().split(':').last.trim()}';
          assistantMessage.isStreaming = false;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
          _currentStatus = null;
        });
        _scrollToBottom();
      }
    }
  }
  
  void _showUpgradeDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: VortexTheme.bgSecondary,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[700],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: VortexTheme.premiumGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.diamond, size: 40, color: Colors.white),
            ),
            const SizedBox(height: 20),
            const Text(
              'نموذج Premium',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'هذا النموذج يتطلب اشتراك Pro للوصول',
              style: TextStyle(color: Colors.grey[400]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            _buildGradientButton(
              'ترقية الآن',
              VortexTheme.premiumGradient,
              () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
                );
              },
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('لاحقاً'),
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }
  
  void _showModelSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => ModelSelectorSheet(
        selectedId: _selectedModelId,
        onSelect: (id) {
          setState(() => _selectedModelId = id);
          Navigator.pop(context);
        },
      ),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      extendBodyBehindAppBar: true,
      drawer: _buildDrawer(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: VortexTheme.darkGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: _currentSession == null || _currentSession!.messages.isEmpty
                    ? _buildWelcomeScreen()
                    : _buildChatList(),
              ),
              _buildInputArea(),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          _buildIconButton(
            icon: Icons.menu_rounded,
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          const SizedBox(width: 12),
          
          Expanded(
            child: GestureDetector(
              onTap: _showModelSelector,
              child: AnimatedBuilder(
                animation: _glowAnimation,
                builder: (context, child) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: VortexTheme.bgCard,
                      borderRadius: VortexTheme.radiusMedium,
                      border: Border.all(
                        color: _selectedModel.primaryColor.withValues(
                          alpha: _isGenerating ? _glowAnimation.value : 0.3,
                        ),
                        width: _isGenerating ? 2 : 1,
                      ),
                      boxShadow: _isGenerating
                          ? VortexTheme.glowShadow(_selectedModel.primaryColor.withValues(alpha: 0.3))
                          : null,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            gradient: _selectedModel.gradient,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(_selectedModel.icon, size: 18, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selectedModel.shortName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              if (_currentStatus != null)
                                Text(
                                  _currentStatus!,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: _selectedModel.primaryColor,
                                  ),
                                )
                              else
                                Text(
                                  _selectedModel.provider,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[600],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Colors.grey[600],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 12),
          
          _buildIconButton(
            icon: Icons.add_comment_rounded,
            onTap: _createNewChat,
            gradient: VortexTheme.primaryGradient,
          ),
        ],
      ),
    );
  }
  
  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onTap,
    LinearGradient? gradient,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          gradient: gradient,
          color: gradient == null ? VortexTheme.bgCard : null,
          borderRadius: VortexTheme.radiusMedium,
          border: gradient == null
              ? Border.all(color: Colors.white.withValues(alpha: 0.1))
              : null,
        ),
        child: Icon(icon, size: 22, color: Colors.white),
      ),
    );
  }
  
  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: VortexTheme.bgSecondary,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 20, 20, 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  VortexTheme.accent.withValues(alpha: 0.2),
                  Colors.transparent,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: VortexTheme.primaryGradient,
                    borderRadius: VortexTheme.radiusMedium,
                  ),
                  child: const Icon(Icons.blur_on, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 14),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'VORTEX AI',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      'Ultra Edition',
                      style: TextStyle(fontSize: 12, color: VortexTheme.accent),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(16),
            child: _buildGradientButton(
              'محادثة جديدة',
              VortexTheme.primaryGradient,
              _createNewChat,
              icon: Icons.add,
            ),
          ),
          
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _sessions.length,
              itemBuilder: (context, index) {
                final session = _sessions[index];
                final isSelected = session.id == _currentSessionId;
                
                return Dismissible(
                  key: Key(session.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 20),
                    decoration: BoxDecoration(
                      color: VortexTheme.error.withValues(alpha: 0.2),
                      borderRadius: VortexTheme.radiusMedium,
                    ),
                    child: const Icon(Icons.delete_outline, color: VortexTheme.error),
                  ),
                  onDismissed: (_) => _deleteSession(session.id),
                  child: GestureDetector(
                    onTap: () => _selectSession(session.id),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? VortexTheme.accent.withValues(alpha: 0.15)
                            : Colors.transparent,
                        borderRadius: VortexTheme.radiusMedium,
                        border: Border.all(
                          color: isSelected
                              ? VortexTheme.accent.withValues(alpha: 0.3)
                              : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 18,
                            color: isSelected ? VortexTheme.accent : Colors.grey[600],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  session.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                    color: isSelected ? Colors.white : Colors.grey[400],
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${session.messageCount} رسالة',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
              ),
            ),
            child: Column(
              children: [
                if (!UserState.isSubscriptionActive)
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: VortexTheme.premiumGradient,
                        borderRadius: VortexTheme.radiusMedium,
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.diamond, color: Colors.white),
                          SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'VORTEX PRO',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'افتح كل النماذج المدفوعة',
                                style: TextStyle(fontSize: 11, color: Colors.white70),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'VORTEX AI v8.0',
                      style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildWelcomeScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 40),
          
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _pulseAnimation.value,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: _selectedModel.gradient,
                    shape: BoxShape.circle,
                    boxShadow: VortexTheme.glowShadow(
                      _selectedModel.primaryColor.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Icon(_selectedModel.icon, size: 50, color: Colors.white),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          
          Text(
            _selectedModel.name,
            style: VortexTheme.h2.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            _selectedModel.description,
            style: VortexTheme.body.copyWith(color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              _buildQuickAction('💻 اكتب لي كود', 'اكتب لي كود Python لحساب الأعداد الأولية'),
              _buildQuickAction('📝 اشرح لي', 'اشرح لي كيف يعمل الذكاء الاصطناعي'),
              _buildQuickAction('💡 فكرة مشروع', 'اقترح علي فكرة مشروع تطبيق مبتكر'),
              _buildQuickAction('🔍 حلل لي', 'حلل لي هذه المشكلة وقدم حلول'),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildQuickAction(String label, String prompt) {
    return GestureDetector(
      onTap: () {
        _inputController.text = prompt;
        _sendMessage();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: VortexTheme.bgCard,
          borderRadius: VortexTheme.radiusMedium,
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Text(label, style: const TextStyle(fontSize: 13)),
      ),
    );
  }
  
  Widget _buildChatList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _currentSession!.messages.length,
      itemBuilder: (context, index) {
        return MessageBubble(
          message: _currentSession!.messages[index],
          glowAnimation: _glowAnimation,
        );
      },
    );
  }
  
  Widget _buildInputArea() {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: BoxDecoration(
        color: VortexTheme.bgSecondary.withValues(alpha: 0.9),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              constraints: const BoxConstraints(maxHeight: 120),
              decoration: BoxDecoration(
                color: VortexTheme.bgCard,
                borderRadius: VortexTheme.radiusLarge,
                border: Border.all(
                  color: _focusNode.hasFocus
                      ? _selectedModel.primaryColor.withValues(alpha: 0.5)
                      : Colors.white.withValues(alpha: 0.1),
                ),
              ),
              child: TextField(
                controller: _inputController,
                focusNode: _focusNode,
                maxLines: null,
                style: const TextStyle(fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'اسأل أي شيء...',
                  hintStyle: TextStyle(color: Colors.grey[700]),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: 12),
          
          GestureDetector(
            onTap: _isGenerating ? null : _sendMessage,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: _isGenerating ? null : _selectedModel.gradient,
                color: _isGenerating ? VortexTheme.bgCard : null,
                borderRadius: VortexTheme.radiusMedium,
                boxShadow: _isGenerating
                    ? null
                    : VortexTheme.glowShadow(_selectedModel.primaryColor.withValues(alpha: 0.3)),
              ),
              child: _isGenerating
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: VortexTheme.accent,
                      ),
                    )
                  : const Icon(Icons.arrow_upward_rounded, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildGradientButton(
    String text,
    LinearGradient gradient,
    VoidCallback onTap, {
    IconData? icon,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: VortexTheme.radiusMedium,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
            ],
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// 10. MESSAGE BUBBLE
// ═══════════════════════════════════════════════════════════════════════════

class MessageBubble extends StatelessWidget {
  final Message message;
  final Animation<double> glowAnimation;

  const MessageBubble({
    super.key,
    required this.message,
    required this.glowAnimation,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == 'user';
    final model = message.modelId != null
        ? ModelRegistry.getById(message.modelId!)
        : ModelRegistry.all[0];

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.85,
        ),
        child: Column(
          crossAxisAlignment:
              isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isUser && message.modelId != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 6, right: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        gradient: model.gradient,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Icon(model.icon, size: 10, color: Colors.white),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      model.shortName,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: model.primaryColor,
                      ),
                    ),
                    if (message.latencyMs != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        '${(message.latencyMs! / 1000).toStringAsFixed(1)}s',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isUser
                    ? VortexTheme.accent.withValues(alpha: 0.15)
                    : VortexTheme.bgCard,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomRight:
                      isUser ? const Radius.circular(4) : const Radius.circular(18),
                  bottomLeft:
                      isUser ? const Radius.circular(18) : const Radius.circular(4),
                ),
                border: Border.all(
                  color: isUser
                      ? VortexTheme.accent.withValues(alpha: 0.3)
                      : Colors.white.withValues(alpha: 0.05),
                ),
              ),
              child: message.isStreaming && message.content.isEmpty
                  ? _buildLoadingIndicator(model)
                  : SelectableText(
                      message.content,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.6,
                        color: Colors.grey[200],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator(AIModel model) {
    return AnimatedBuilder(
      animation: glowAnimation,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(model.primaryColor),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              message.streamStatus ?? 'يفكر...',
              style: TextStyle(
                color: model.primaryColor,
                fontSize: 13,
              ),
            ),
          ],
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// 11. MODEL SELECTOR SHEET
// ═══════════════════════════════════════════════════════════════════════════

class ModelSelectorSheet extends StatelessWidget {
  final String selectedId;
  final Function(String) onSelect;

  const ModelSelectorSheet({
    super.key,
    required this.selectedId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: VortexTheme.bgSecondary,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'اختر المحرك',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'اختر النموذج المناسب لمهمتك',
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _buildCategory('✨ VORTEX SPECIAL', ModelCategory.vortex),
                    _buildCategory('🧠 تفكير ومنطق', ModelCategory.reasoning),
                    _buildCategory('💻 برمجة', ModelCategory.coding),
                    _buildCategory('⚡ سريع', ModelCategory.fast),
                    _buildCategory('🎨 إبداعي', ModelCategory.creative),
                    _buildCategory('👑 Premium', ModelCategory.premium),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategory(String title, ModelCategory category) {
    final models = ModelRegistry.getByCategory(category);
    if (models.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey[500],
            ),
          ),
        ),
        ...models.map((model) => _buildModelCard(model)),
      ],
    );
  }

  Widget _buildModelCard(AIModel model) {
    final isSelected = model.id == selectedId;
    final canUse = UserState.canUseModel(model);

    return GestureDetector(
      onTap: () => onSelect(model.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: isSelected ? model.gradient.scale(0.15) : null,
          color: isSelected ? null : VortexTheme.bgCard,
          borderRadius: VortexTheme.radiusMedium,
          border: Border.all(
            color: isSelected
                ? model.primaryColor
                : Colors.white.withValues(alpha: 0.05),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: model.gradient,
                borderRadius: VortexTheme.radiusSmall,
              ),
              child: Icon(model.icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        model.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: isSelected ? Colors.white : Colors.grey[300],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (model.isFree || model.isVortex)
                        _buildBadge('Free', VortexTheme.success),
                      if (model.isPremium)
                        _buildBadge('PRO', VortexTheme.premium),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    model.description,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.memory, size: 12, color: Colors.grey[700]),
                      const SizedBox(width: 4),
                      Text(
                        model.contextWindow,
                        style: TextStyle(fontSize: 10, color: Colors.grey[700]),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        model.provider,
                        style: TextStyle(fontSize: 10, color: Colors.grey[700]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: model.primaryColor, size: 24)
            else if (!canUse)
              const Icon(Icons.lock, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 9, color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

extension GradientExtension on LinearGradient {
  LinearGradient scale(double factor) {
    return LinearGradient(
      colors: colors.map((c) => c.withValues(alpha: factor)).toList(),
      begin: begin,
      end: end,
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// 12. ANIMATED BUILDER - Widget مخصص صحيح
// ═══════════════════════════════════════════════════════════════════════════

class AnimatedBuilder extends StatelessWidget {
  final Animation<double> animation;
  final Widget Function(BuildContext context, Widget? child) builder;
  final Widget? child;

  const AnimatedBuilder({
    super.key,
    required this.animation,
    required this.builder,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder2(
      animation: animation,
      builder: builder,
      child: child,
    );
  }
}

class AnimatedBuilder2 extends AnimatedWidget {
  final Widget Function(BuildContext context, Widget? child) builder;
  final Widget? child;

  const AnimatedBuilder2({
    super.key,
    required Animation<double> animation,
    required this.builder,
    this.child,
  }) : super(listenable: animation);

  @override
  Widget build(BuildContext context) {
    return builder(context, child);
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// 13. SUBSCRIPTION SCREEN
// ═══════════════════════════════════════════════════════════════════════════

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Set<String> _selectedModels = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  double get _totalPrice {
    double total = 0;
    for (var id in _selectedModels) {
      final model = ModelRegistry.getById(id);
      total += model.finalPriceEGP;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('الاشتراكات'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: VortexTheme.accent,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: 'الباقات'),
            Tab(text: 'تخصيص'),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: VortexTheme.darkGradient),
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildPackagesTab(),
            _buildCustomTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildPackagesTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        SizedBox(height: MediaQuery.of(context).padding.top + 80),
        
        _buildPackageCard(
          name: 'VORTEX PRO',
          price: 1500,
          features: [
            'جميع النماذج المدفوعة',
            'Claude 3.5 Sonnet',
            'GPT-4o',
            'Gemini 2.0 Pro',
            'أولوية في الاستجابة',
            'دعم فني مباشر',
          ],
          gradient: VortexTheme.premiumGradient,
          modelIds: ModelRegistry.premiumModels.map((m) => m.id).toList(),
        ),
        const SizedBox(height: 20),
        
        _buildPackageCard(
          name: 'STARTER',
          price: 500,
          features: [
            'نموذج Claude 3.5 Sonnet',
            'سياق 200K توكن',
            'مثالي للكتابة والتحليل',
          ],
          gradient: LinearGradient(
            colors: [VortexTheme.secondary, VortexTheme.secondary.withValues(alpha: 0.7)],
          ),
          modelIds: ['anthropic/claude-3.5-sonnet'],
        ),
      ],
    );
  }

  Widget _buildPackageCard({
    required String name,
    required int price,
    required List<String> features,
    required LinearGradient gradient,
    required List<String> modelIds,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: VortexTheme.bgCard,
        borderRadius: VortexTheme.radiusLarge,
        border: Border.all(
          color: gradient.colors.first.withValues(alpha: 0.5),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: VortexTheme.radiusSmall,
            ),
            child: Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                intl.NumberFormat('#,###').format(price),
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  ' EGP/شهر',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...features.map((f) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Icon(Icons.check_circle,
                        color: gradient.colors.first, size: 20),
                    const SizedBox(width: 10),
                    Text(f, style: TextStyle(color: Colors.grey[300])),
                  ],
                ),
              )),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () => _goToPayment(price.toDouble(), modelIds),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: VortexTheme.radiusMedium,
              ),
              child: const Center(
                child: Text(
                  'اشترك الآن',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomTab() {
    final premiumModels = ModelRegistry.premiumModels;

    return Column(
      children: [
        SizedBox(height: MediaQuery.of(context).padding.top + 100),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'اختر النماذج التي تريدها',
            style: TextStyle(fontSize: 16, color: Colors.grey[400]),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: premiumModels.length,
            itemBuilder: (context, index) {
              final model = premiumModels[index];
              final isSelected = _selectedModels.contains(model.id);

              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      _selectedModels.remove(model.id);
                    } else {
                      _selectedModels.add(model.id);
                    }
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: VortexTheme.bgCard,
                    borderRadius: VortexTheme.radiusMedium,
                    border: Border.all(
                      color: isSelected
                          ? model.primaryColor
                          : Colors.white.withValues(alpha: 0.05),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          gradient: model.gradient,
                          borderRadius: VortexTheme.radiusSmall,
                        ),
                        child: Icon(model.icon, color: Colors.white),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              model.name,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              model.provider,
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${model.finalPriceEGP.toInt()} EGP',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: model.primaryColor,
                            ),
                          ),
                          Text(
                            '/شهر',
                            style:
                                TextStyle(fontSize: 10, color: Colors.grey[700]),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? model.primaryColor
                              : Colors.transparent,
                          border: Border.all(
                            color: isSelected
                                ? model.primaryColor
                                : Colors.grey[700]!,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: isSelected
                            ? const Icon(Icons.check,
                                size: 16, color: Colors.white)
                            : null,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(
              20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
          decoration: BoxDecoration(
            color: VortexTheme.bgSecondary,
            border: Border(
              top: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('الإجمالي', style: TextStyle(color: Colors.grey)),
                    Text(
                      '${_totalPrice.toInt()} EGP',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: _selectedModels.isNotEmpty
                    ? () => _goToPayment(_totalPrice, _selectedModels.toList())
                    : null,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  decoration: BoxDecoration(
                    gradient: _selectedModels.isNotEmpty
                        ? VortexTheme.primaryGradient
                        : null,
                    color: _selectedModels.isEmpty ? Colors.grey[800] : null,
                    borderRadius: VortexTheme.radiusMedium,
                  ),
                  child: const Text(
                    'متابعة الدفع',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _goToPayment(double amount, List<String> modelIds) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentScreen(amount: amount, modelIds: modelIds),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// 14. PAYMENT SCREEN - تم تصحيح Radio
// ═══════════════════════════════════════════════════════════════════════════

class PaymentScreen extends StatefulWidget {
  final double amount;
  final List<String> modelIds;

  const PaymentScreen({
    super.key,
    required this.amount,
    required this.modelIds,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  File? _receiptImage;
  bool _isLoading = false;
  int _selectedMethod = 0;

  static const String instaPayHandle = 'vortex.ai@instapay';
  static const String vodafoneCash = '01012345678';

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _receiptImage = File(image.path));
    }
  }

  Future<void> _submitPayment() async {
    if (_receiptImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى رفع صورة الإيصال')),
      );
      return;
    }

    setState(() => _isLoading = true);

    await Future.delayed(const Duration(seconds: 3));

    UserState.isLoggedIn = true;
    UserState.isSubscriptionActive = true;
    UserState.unlockedModelIds = widget.modelIds;
    UserState.subscriptionExpiry =
        DateTime.now().add(const Duration(days: 30));

    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('إتمام الدفع'),
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: VortexTheme.darkGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: VortexTheme.primaryGradient,
                    borderRadius: VortexTheme.radiusLarge,
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'المبلغ المطلوب',
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${intl.NumberFormat('#,###').format(widget.amount)} EGP',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                const Text(
                  'طريقة الدفع',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),

                _buildPaymentMethod(
                  0,
                  'InstaPay',
                  instaPayHandle,
                  Icons.account_balance,
                  VortexTheme.accent,
                ),
                const SizedBox(height: 10),
                _buildPaymentMethod(
                  1,
                  'Vodafone Cash',
                  vodafoneCash,
                  Icons.phone_android,
                  VortexTheme.error,
                ),
                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: VortexTheme.bgCard,
                    borderRadius: VortexTheme.radiusMedium,
                    border: Border.all(
                        color: VortexTheme.warning.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.info_outline,
                              color: VortexTheme.warning, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'خطوات الدفع',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: VortexTheme.warning),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildStep('1', 'حول المبلغ للحساب أعلاه'),
                      _buildStep('2', 'خذ لقطة شاشة للإيصال'),
                      _buildStep('3', 'ارفع الإيصال هنا'),
                      _buildStep('4', 'سيتم تفعيل حسابك خلال دقائق'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                const Text(
                  'رفع إيصال الدفع',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),

                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: VortexTheme.bgCard,
                      borderRadius: VortexTheme.radiusMedium,
                      border: Border.all(
                        color: _receiptImage != null
                            ? VortexTheme.success
                            : Colors.white.withValues(alpha: 0.1),
                        width: _receiptImage != null ? 2 : 1,
                      ),
                    ),
                    child: _receiptImage != null
                        ? ClipRRect(
                            borderRadius: VortexTheme.radiusMedium,
                            child: Image.file(_receiptImage!, fit: BoxFit.cover),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.cloud_upload_outlined,
                                  size: 48, color: Colors.grey[700]),
                              const SizedBox(height: 12),
                              Text(
                                'اضغط لرفع الإيصال',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 32),

                GestureDetector(
                  onTap: _isLoading ? null : _submitPayment,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      gradient: _receiptImage != null && !_isLoading
                          ? VortexTheme.primaryGradient
                          : null,
                      color: _receiptImage == null || _isLoading
                          ? Colors.grey[800]
                          : null,
                      borderRadius: VortexTheme.radiusMedium,
                    ),
                    child: Center(
                      child: _isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'تأكيد الدفع',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentMethod(
    int index,
    String name,
    String value,
    IconData icon,
    Color color,
  ) {
    final isSelected = _selectedMethod == index;

    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = index),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: VortexTheme.bgCard,
          borderRadius: VortexTheme.radiusMedium,
          border: Border.all(
            color: isSelected ? color : Colors.white.withValues(alpha: 0.05),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: VortexTheme.radiusSmall,
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(value, style: TextStyle(color: Colors.grey[500])),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.copy, size: 20),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم النسخ')),
                );
              },
            ),
            // ✅ تم استبدال Radio بـ Container مخصص
            GestureDetector(
              onTap: () => setState(() => _selectedMethod = index),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? color : Colors.grey[600]!,
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? Center(
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                      )
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: VortexTheme.accent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: VortexTheme.accent),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(text, style: TextStyle(color: Colors.grey[400], fontSize: 13)),
        ],
      ),
    );
  }
}
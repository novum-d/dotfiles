{
  # FlakeとHome Managerの双方が参照する、秘密情報を含まない共通値。
  # Codexのラッパーはpreferredを優先し、利用できない場合だけfallbackを使う。
  codexModels = {
    preferred = {
      model = "gpt-6.2-astra";
      reasoningEffort = "high";
    };
    fallback = {
      model = "gpt-5.5";
      reasoningEffort = "high";
    };
  };

  # システムユーザーとHome Managerユーザーを同じ名前で接続する。
  username = "novumd";
}

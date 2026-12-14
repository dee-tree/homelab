{...}: {
  version = "1.3.19";
  endpoints.custom = [
    {
      name = "OpenRouter";
      apiKey = "\${OPENROUTER_API_KEY}";
      baseURL = "https://openrouter.ai/api/v1";
      models = {
        default = ["openai/gpt-4o-mini"];
        fetch = true;
      };
      titleConvo = true;
    }
  ];
}

{...}: {
  version = "1.3.19";
  cache = true;

  memory = {
    disabled = false;
  };

  interface.webSearch = true;
  interface.agents = true;

  interface.schedules = {
    use = true;
    create = true;
    maxPerUser = 25;
    minIntervalMinutes = 60;
    autoDisableAfterFailures = 5;
    fireConcurrency = 5;
    requireProject = false;
  };

  endpoints.custom = [
    {
      name = "OpenRouter";
      apiKey = "\${OPENROUTER_API_KEY}";
      baseURL = "https://openrouter.ai/api/v1";
      models = {
        default = [
          "deepseek/deepseek-v4.1-flash-1214"
          "z-ai/glm-5.3-flash"
          "openai/gpt-5.6-luna"
          "openai/gpt-6.2-sol"
          "anthropic/claude-sonnet-5.5"
        ];
        fetch = true;
      };
      titleConvo = true;
    }
  ];

  webSearch = {
    searchProvider = "searxng";
    searxngInstanceUrl = "http://librechat-searxng:8080";
    scraperProvider = "keenable";
    keenableApiKey = "\${KEENABLE_API_KEY}";
    rerankerType = "none";
    allowedAddresses = [
      "librechat-searxng:8080"
    ];
    searxngSearchOptions = {
      engines = ["google" "bing" "startpage" "brave" "mojeek" "duckduckgo" "wikipedia" "arxiv" "github" "google scholar"];
      language = "en";
    };
  };
}

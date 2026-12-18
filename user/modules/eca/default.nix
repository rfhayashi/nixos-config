{ config, ...}:
{
  sops.secrets."openrouter/api_key" = {};

  home.file.".config/eca/config.json".text = builtins.toJSON {
    defaultAgent = "code-openai";
    agent = {
      plan.defaultModel = "openai/gpt-6.3-astra";
      code-openai = {
        "inherit" = "code";
        defaultModel = "openai/gpt-6.2-sol";
      };
      code-deepseek = {
        "inherit" = "code";
        defaultModel = "openrouter/deepseek/deepseek-v4.1-flash";
      };
      code-mistral = {
        "inherit" = "code";
        defaultModel = "openrouter/mistralai/mistral-5-flash";
      };
    };
    rewrite.model = "openai/gpt-5.5";
    chat.defaultTrust = true;
    plugins.install = [
      "caveman"
    ];
    providers = {
      openrouter = {
	api = "openai-chat";
	url = "https://openrouter.ai/api/v1";
	key = "\${cmd: cat ${config.sops.secrets."openrouter/api_key".path}}";
      };
    };
  };
}

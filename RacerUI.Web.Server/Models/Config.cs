using System.Text.Json.Serialization;

namespace RacerUI.Models
{
    public class Config
    {
        public string Version { get; set; } = "";
        public string InstallDir { get; set; } = "";
        public ConfigAdmin Admin { get; set; } = new();
        public ConfigLLM LLM { get; set; } = new();
    }

    public class ConfigAdmin
    {
        public string Username { get; set; } = "";
        public string Pass { get; set; } = "";
    }

    public class LLMConfig
    {
        public string PrivateKey { get; set; } = "";
    }

    public class ConfigLLM
    {
        public LLMConfig Qwen { get; set; } = new();
        public LLMConfig ChatGPT { get; set; } = new();
        public LLMConfig Gemini { get; set; } = new();
        public LLMConfig Claude { get; set; } = new();
        public LLMConfig StabilityAI { get; set; } = new();
    }
}

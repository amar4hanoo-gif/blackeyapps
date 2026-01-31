using System.Text.Json;
using Microsoft.Data.SqlClient;
using StoreAPI.Models;

namespace StoreAPI.Services;

public class DatabaseSettingsService
{
    private readonly string _settingsPath;
    private DatabaseSettings _settings;
    private readonly object _lock = new();

    public DatabaseSettingsService(IWebHostEnvironment env)
    {
        _settingsPath = Path.Combine(env.ContentRootPath, "dbsettings.json");
        _settings = LoadSettings();
        
        // طباعة للتأكد
        Console.WriteLine($"✅ Database Settings Loaded:");
        Console.WriteLine($"   Server: {_settings.ServerName}");
        Console.WriteLine($"   Database: {_settings.DatabaseName}");
        Console.WriteLine($"   Windows Auth: {_settings.UseWindowsAuth}");
    }

    public DatabaseSettings GetSettings()
    {
        lock (_lock)
        {
            return _settings;
        }
    }

    public string GetConnectionString()
    {
        lock (_lock)
        {
            if (_settings == null)
            {
                _settings = LoadSettings();
            }
            
            var connStr = _settings.GetConnectionString();
            
            if (string.IsNullOrEmpty(connStr))
            {
                throw new InvalidOperationException("Connection string is empty. Please configure database settings.");
            }
            
            return connStr;
        }
    }

    public void SaveSettings(DatabaseSettings settings)
    {
        lock (_lock)
        {
            _settings = settings;
            var json = JsonSerializer.Serialize(settings, new JsonSerializerOptions
            {
                WriteIndented = true
            });
            File.WriteAllText(_settingsPath, json);
            Console.WriteLine($"✅ Settings saved to: {_settingsPath}");
        }
    }

    private DatabaseSettings LoadSettings()
    {
        try
        {
            Console.WriteLine($"📂 Loading settings from: {_settingsPath}");
            
            if (File.Exists(_settingsPath))
            {
                var json = File.ReadAllText(_settingsPath);
                var settings = JsonSerializer.Deserialize<DatabaseSettings>(json);
                
                if (settings != null)
                {
                    Console.WriteLine("✅ Settings loaded successfully");
                    return settings;
                }
            }
            else
            {
                Console.WriteLine("⚠️ Settings file not found, creating default...");
            }
        }
        catch (Exception ex)
        {
            Console.WriteLine($"❌ Error loading settings: {ex.Message}");
        }

        // إنشاء إعدادات افتراضية
        var defaultSettings = new DatabaseSettings
        {
            ServerName = ".\\SQLEXPRESS",
            DatabaseName = "bl",
            UseWindowsAuth = true,
            UserName = "",
            Password = ""
        };
        
        SaveSettings(defaultSettings);
        return defaultSettings;
    }

    public async Task<(bool Success, string Message)> TestConnectionAsync(DatabaseSettings? settings = null)
    {
        try
        {
            settings ??= _settings;
            var connStr = settings.GetConnectionString();
            
            Console.WriteLine($"🔌 Testing connection: {connStr}");
            
            using var conn = new SqlConnection(connStr);
            await conn.OpenAsync();
            
            Console.WriteLine("✅ Connection successful");
            return (true, "تم الاتصال بنجاح");
        }
        catch (Exception ex)
        {
            Console.WriteLine($"❌ Connection failed: {ex.Message}");
            return (false, $"فشل الاتصال: {ex.Message}");
        }
    }

    public async Task<List<string>> GetDatabasesAsync(string serverName, bool useWindowsAuth, string userName, string password)
    {
        var databases = new List<string>();

        try
        {
            var builder = new SqlConnectionStringBuilder
            {
                DataSource = serverName,
                InitialCatalog = "master",
                TrustServerCertificate = true,
                ConnectTimeout = 10
            };

            if (useWindowsAuth)
            {
                builder.IntegratedSecurity = true;
            }
            else
            {
                builder.IntegratedSecurity = false;
                builder.UserID = userName;
                builder.Password = password;
            }

            using var conn = new SqlConnection(builder.ConnectionString);
            await conn.OpenAsync();

            using var cmd = new SqlCommand(
                "SELECT name FROM sys.databases WHERE database_id > 4 ORDER BY name", conn);
            
            using var reader = await cmd.ExecuteReaderAsync();
            while (await reader.ReadAsync())
            {
                databases.Add(reader["name"].ToString()!);
            }
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Error getting databases: {ex.Message}");
        }

        return databases;
    }

    public List<string> GetAvailableServers()
    {
        var servers = new List<string>
        {
            ".",
            ".\\SQLEXPRESS",
            "(local)",
            Environment.MachineName,
            $"{Environment.MachineName}\\SQLEXPRESS"
        };

        return servers;
    }
}
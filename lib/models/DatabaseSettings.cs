using Microsoft.Data.SqlClient;

namespace StoreAPI.Models;

public class DatabaseSettings
{
    public string ServerName { get; set; } = ".\\SQLEXPRESS";
    public string DatabaseName { get; set; } = "bl";
    public bool UseWindowsAuth { get; set; } = true;
    public string UserName { get; set; } = "";
    public string Password { get; set; } = "";

    public string GetConnectionString()
    {
        if (string.IsNullOrWhiteSpace(ServerName))
        {
            ServerName = ".\\SQLEXPRESS";
        }
        
        if (string.IsNullOrWhiteSpace(DatabaseName))
        {
            DatabaseName = "bl";
        }

        var builder = new SqlConnectionStringBuilder
        {
            DataSource = ServerName,
            InitialCatalog = DatabaseName,
            TrustServerCertificate = true,
            ConnectTimeout = 30
        };

        if (UseWindowsAuth)
        {
            builder.IntegratedSecurity = true;
        }
        else
        {
            builder.IntegratedSecurity = false;
            builder.UserID = UserName ?? "";
            builder.Password = Password ?? "";
        }

        return builder.ConnectionString;
    }
}

public class TestConnectionRequest
{
    public string ServerName { get; set; } = "";
    public string DatabaseName { get; set; } = "";
    public bool UseWindowsAuth { get; set; } = true;
    public string UserName { get; set; } = "";
    public string Password { get; set; } = "";
}
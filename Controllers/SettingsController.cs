using Microsoft.AspNetCore.Mvc;
using StoreAPI.Models;
using StoreAPI.Services;

namespace StoreAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
public class SettingsController : ControllerBase
{
    private readonly DatabaseSettingsService _settingsService;

    public SettingsController(DatabaseSettingsService settingsService)
    {
        _settingsService = settingsService;
    }

    [HttpGet("database")]
    public IActionResult GetSettings()
    {
        try
        {
            var settings = _settingsService.GetSettings();
            
            return Ok(new
            {
                success = true,
                data = new
                {
                    settings.ServerName,
                    settings.DatabaseName,
                    settings.UseWindowsAuth,
                    settings.UserName,
                    password = ""
                }
            });
        }
        catch (Exception ex)
        {
            return Ok(new { success = false, message = ex.Message });
        }
    }

    [HttpPost("database")]
    public async Task<IActionResult> SaveSettings([FromBody] DatabaseSettings settings)
    {
        try
        {
            var (success, message) = await _settingsService.TestConnectionAsync(settings);
            
            if (!success)
            {
                return Ok(new { success = false, message });
            }

            _settingsService.SaveSettings(settings);

            return Ok(new
            {
                success = true,
                message = "تم حفظ الإعدادات بنجاح"
            });
        }
        catch (Exception ex)
        {
            return Ok(new { success = false, message = ex.Message });
        }
    }

    [HttpPost("test-connection")]
    public async Task<IActionResult> TestConnection([FromBody] TestConnectionRequest request)
    {
        try
        {
            var settings = new DatabaseSettings
            {
                ServerName = request.ServerName,
                DatabaseName = request.DatabaseName,
                UseWindowsAuth = request.UseWindowsAuth,
                UserName = request.UserName,
                Password = request.Password
            };

            var (success, message) = await _settingsService.TestConnectionAsync(settings);

            return Ok(new { success, message });
        }
        catch (Exception ex)
        {
            return Ok(new { success = false, message = ex.Message });
        }
    }

    [HttpGet("servers")]
    public IActionResult GetServers()
    {
        try
        {
            var servers = _settingsService.GetAvailableServers();
            return Ok(new { success = true, data = servers });
        }
        catch (Exception ex)
        {
            return Ok(new { success = false, message = ex.Message });
        }
    }

    [HttpPost("databases")]
    public async Task<IActionResult> GetDatabases([FromBody] TestConnectionRequest request)
    {
        try
        {
            var databases = await _settingsService.GetDatabasesAsync(
                request.ServerName,
                request.UseWindowsAuth,
                request.UserName,
                request.Password
            );

            return Ok(new { success = true, data = databases });
        }
        catch (Exception ex)
        {
            return Ok(new { success = false, message = ex.Message });
        }
    }

    [HttpGet("connection-info")]
    public async Task<IActionResult> GetConnectionInfo()
    {
        try
        {
            var settings = _settingsService.GetSettings();
            var (success, message) = await _settingsService.TestConnectionAsync(settings);

            return Ok(new
            {
                success = true,
                data = new
                {
                    serverName = settings.ServerName,
                    databaseName = settings.DatabaseName,
                    authType = settings.UseWindowsAuth ? "Windows" : "SQL Server",
                    isConnected = success,
                    statusMessage = message
                }
            });
        }
        catch (Exception ex)
        {
            return Ok(new { success = false, message = ex.Message });
        }
    }
}
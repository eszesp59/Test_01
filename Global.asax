<%@ Application Language="C#" %>
using System;
using System.Web.Routing;
using SwaggerWcf;

namespace WcfService
{
    public class Global : System.Web.HttpApplication
    {
        protected void Application_Start(object sender, EventArgs e)
        {
            RouteTable.Routes.Add(new ServiceRoute("api-docs", new SwaggerWcfEndpoint(), typeof(SwaggerWcf.ISwaggerWcfEndpoint)));
        }
    }
}
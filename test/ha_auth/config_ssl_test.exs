defmodule HaAuth.ConfigSslTest do
  use ExUnit.Case, async: false

  setup do
    prev = Application.get_env(:ha_auth, :verify_ssl)
    on_exit(fn -> Application.put_env(:ha_auth, :verify_ssl, prev) end)
  end

  test "verify off skips certificate checks" do
    Application.put_env(:ha_auth, :verify_ssl, false)
    assert HaAuth.Config.ssl_options() == [verify: :verify_none]
  end

  test "verify on passes CA certs and hostname matching" do
    Application.put_env(:ha_auth, :verify_ssl, true)
    opts = HaAuth.Config.ssl_options()
    assert opts[:verify] == :verify_peer
    assert is_list(opts[:cacerts]) and opts[:cacerts] != []
    assert opts[:customize_hostname_check][:match_fun]
  end

  @tag :external
  test "verified TLS handshake with a public host succeeds" do
    Application.put_env(:ha_auth, :verify_ssl, true)
    assert {:ok, sock} = :ssl.connect(~c"hex.pm", 443, HaAuth.Config.ssl_options(), 5_000)
    :ssl.close(sock)
  end
end

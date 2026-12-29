resource "azurerm_resource_group" "rg" {
  location = "central india"
  name     = "rozy"
}

resource "azurerm_storage_account" "store" {
  resource_group_name      = "rozy"
  name                     = "storerozy"
  location                 = "central india"
  depends_on               = [azurerm_resource_group.rg]
  account_tier             = "Standard"
  account_replication_type = "LRS"
}
resource "azurerm_storage_container" "container-rozy" {
  name                  = "boxofmystatefile"
  storage_account_id    = azurerm_storage_account.store.id
  container_access_type = "private"

}

resource "azurerm_virtual_network" "vnet" {
  resource_group_name = "rozy"
  name                = "rozy-vnet"
  location            = "central india"
  depends_on          = [azurerm_resource_group.rg]
  address_space       = ["10.23.0.0/18"]
}

resource "azurerm_subnet" "sub" {
  name                 = "vnet-subnet"
  virtual_network_name = "rozy-vnet"
  depends_on           = [azurerm_virtual_network.vnet]
  address_prefixes     = ["10.23.23.0/24"]
  resource_group_name  = "rozy"

}


resource "azurerm_network_interface" "nic" {
  name                = "subnet-nic"
  resource_group_name = "rozy"
  location            = "central india"
  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.sub.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.public-ip.id
  }
}

resource "azurerm_public_ip" "public-ip" {
  resource_group_name = "rozy"
  location            = "central india"
  name                = "rozy-pip"
  depends_on          = [azurerm_resource_group.rg]
  allocation_method   = "Static"
  sku                 = "Standard"

}


resource "azurerm_network_security_group" "subnet-nsg" {
  name                = "nsg-rozy"
  location            = "central india"
  resource_group_name = "rozy"

  security_rule {
    name                       = "allow-http"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
    description                = "Allow inbound HTTP traffic"
  }

}

resource "azurerm_subnet_network_security_group_association" "nsg_association" {
  subnet_id                 = azurerm_subnet.sub.id
  network_security_group_id = azurerm_network_security_group.subnet-nsg.id
}

resource "azurerm_windows_virtual_machine" "winvm" {
  name                = "windows-vm"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = "Standard_B2s"

  admin_username = "userrozy"
  admin_password = "Windowvm@123456"

  network_interface_ids = [
    azurerm_network_interface.nic.id
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-datacenter-azure-edition"
    version   = "latest"
  }
}

# resource"azurerm_linux_virtual_machine""vm"{
#     name="backend-vm"
#     resource_group_name="rozy"
#     location="central india"
#     size="Standard_B1s"
#     admin_username="userrozy"
#     network_interface_ids=[azurerm_network_interface.nic.id]
#     admin_ssh_key{
#         username="userrozy"
#         public_key=
#     }
#         os_disk{
#             caching="ReadWrite"
#             storage_account_type="Standard_LRS"
#         }
#         source_image_reference{
#             publisher="Canonical"
#             offer="0001-com-ubuntu-server-jammy"
#             sku="22_04-Its"
#             version="latest"
#         }

#     }

resource "azurerm_resource_provider_registration" "keyvault" {
  name = "Microsoft.KeyVault"
}

data "azurerm_client_config" "current" {}

resource "random_string" "kv_suffix" {
  length  = 6
  upper   = false
  special = false
}

resource "azurerm_key_vault" "kv" {
  name                       = "kv-rozy0987"
  resource_group_name        = azurerm_resource_group.rg.name
  location                   = azurerm_resource_group.rg.location
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
  soft_delete_retention_days = 7
   depends_on = [
    azurerm_resource_provider_registration.keyvault
  ]
}

# Aapko secrets banane/padhne ki permission
resource "azurerm_key_vault_secret" "password" {
  name         = "vm-password"
  value        = "yourstrongpassword"
  key_vault_id = azurerm_key_vault.kv.id
}

resource "azurerm_key_vault_secret" "username" {
  name         = "vm-username"
  value        = "yourstrongpassword"
  key_vault_id = azurerm_key_vault.kv.id
}

# # resource "azurerm_key_vault_secret" "db_password" {
# #   name         = "db-password"
# #   value        = var.db_password
# #   key_vault_id = azurerm_key_vault.kv.id
# #   depends_on   = [azurerm_role_assignment.kv_officer]
# # }

output "key_vault_name" {
  value = azurerm_key_vault.kv.name
}


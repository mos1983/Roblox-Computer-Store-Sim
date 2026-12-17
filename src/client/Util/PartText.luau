--!strict
-- PartText.luau — ข้อความสั้นๆ ของชิ้นส่วนบนการ์ด ใช้ร่วมกันทั้งหน้า Assemble และแอป Shop & Ship

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Types = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Types"))

type AnyPart = Types.AnyPart

local PartText = {}

local function sizeText(sizeGB: number): string
	if sizeGB >= 1000 then
		return `{sizeGB / 1000}TB`
	end
	return `{sizeGB}GB`
end

-- สเปกสั้นๆ แยกตามหมวด
function PartText.spec(part: AnyPart): string
	if part.category == "CPU" then
		local cpu = part :: Types.CPU
		return `{cpu.cores}C / {cpu.threads}T · {cpu.socket}`
	elseif part.category == "Mainboard" then
		local board = part :: Types.Mainboard
		return `{board.socket} · {board.ramType} · {board.formFactor}`
	elseif part.category == "RAM" then
		local ram = part :: Types.RAM
		return `{ram.ramType} {ram.sizeGB}GB · {ram.speedMHz} MHz`
	elseif part.category == "GPU" then
		local gpu = part :: Types.GPU
		return `{gpu.vramGB}GB VRAM · {gpu.watt}W`
	elseif part.category == "Storage" then
		local storage = part :: Types.Storage
		local kind = if storage.storageKind == "SATA_SSD" then "SATA SSD" else storage.storageKind
		return `{kind} {sizeText(storage.sizeGB)}`
	elseif part.category == "PSU" then
		local psu = part :: Types.PSU
		return `{psu.wattOutput}W · {psu.efficiency}`
	end
	local case = part :: Types.Case
	return `{table.concat(case.supportedFormFactors, "/")} · GPU ≤{case.maxGpuLengthMM}mm`
end

-- ป้ายบนการ์ด: Storage บอกชนิด (ผู้เล่นแยก SSD / HDD ได้) หมวดอื่นบอก tier
function PartText.tag(part: AnyPart): string
	if part.category == "Storage" then
		local kind = (part :: Types.Storage).storageKind
		return if kind == "NVMe" then "NVMe SSD" elseif kind == "SATA_SSD" then "SATA SSD" else "HDD"
	end
	return `TIER {part.tier}`
end

return table.freeze(PartText)

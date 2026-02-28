import hilog from '@ohos.hilog'
import fs from '@ohos.file.fs'
import util from '@ohos.util'
import common from '@ohos.app.ability.common'

export interface SkillInfo {
  name: string
  description: string
  location: string
}

export class SkillService {
  private context: common.UIAbilityContext
  private static skills: Map<string, SkillInfo> = new Map()
  private static initialized: boolean = false

  constructor(context: common.UIAbilityContext) {
    this.context = context
  }

  async initialize(): Promise<void> {
    if (SkillService.initialized) {
      return
    }

    hilog.info(0x0000, 'SkillService', 'Initializing skill service')
    
    const skillDirs = [
      `${this.context.filesDir}/.opencode/skills`,
      `${this.context.filesDir}/.claude/skills`
    ]

    for (const dir of skillDirs) {
      await this.scanDirectory(dir)
    }

    SkillService.initialized = true
    hilog.info(0x0000, 'SkillService', `Found ${SkillService.skills.size} skills`)
  }

  private async scanDirectory(dirPath: string): Promise<void> {
    try {
      const dirStat = await fs.stat(dirPath)
      if (!dirStat.isDirectory()) {
        return
      }

      const skillDirs = await fs.listFile(dirPath)
      
      for (const skillDir of skillDirs) {
        const skillPath = `${dirPath}/${skillDir}`
        const skillFile = `${skillPath}/SKILL.md`
        
        try {
          const skillFileStat = await fs.stat(skillFile)
          if (skillFileStat.isFile()) {
            await this.loadSkill(skillFile, skillDir)
          }
        } catch (error) {
          hilog.debug(0x0000, 'SkillService', `No SKILL.md in ${skillDir}`)
        }
      }
    } catch (error) {
      hilog.debug(0x0000, 'SkillService', `Directory not found: ${dirPath}`)
    }
  }

  private async loadSkill(skillFile: string, expectedName: string): Promise<void> {
    try {
      const content = await this.readFileContent(skillFile)
      const skill = this.parseSkill(content, skillFile)
      
      if (skill && skill.name === expectedName) {
        SkillService.skills.set(skill.name, skill)
        hilog.info(0x0000, 'SkillService', `Loaded skill: ${skill.name}`)
      } else if (skill) {
        hilog.warn(0x0000, 'SkillService', `Skill name mismatch: expected ${expectedName}, got ${skill.name}`)
      }
    } catch (error) {
      hilog.error(0x0000, 'SkillService', `Failed to load skill from ${skillFile}: ${error}`)
    }
  }

  private async readFileContent(path: string): Promise<string> {
    const fileStat = await fs.stat(path)
    const file = fs.openSync(path, fs.OpenMode.READ_ONLY)
    const buffer = new ArrayBuffer(fileStat.size)
    fs.readSync(file.fd, buffer)
    fs.closeSync(file)
    
    const decoder = new util.TextDecoder('utf-8')
    return decoder.decodeWithStream(new Uint8Array(buffer))
  }

  private parseSkill(content: string, location: string): SkillInfo | null {
    try {
      const frontmatterRegex = new RegExp('^---\n([\\s\\S]*?)\n---')
      const frontmatterMatch = content.match(frontmatterRegex)
      if (!frontmatterMatch) {
        hilog.warn(0x0000, 'SkillService', 'No frontmatter found in skill')
        return null
      }

      const frontmatter = frontmatterMatch[1]
      const nameRegex = new RegExp('^name:\\s*(.+)$', 'm')
      const descRegex = new RegExp('^description:\\s*(.+)$', 'm')
      const nameMatch = frontmatter.match(nameRegex)
      const descMatch = frontmatter.match(descRegex)

      if (!nameMatch || !descMatch) {
        hilog.warn(0x0000, 'SkillService', 'Missing required frontmatter fields')
        return null
      }

      const name = nameMatch[1].trim()
      const description = descMatch[1].trim()

      if (!this.validateSkillName(name)) {
        hilog.warn(0x0000, 'SkillService', `Invalid skill name: ${name}`)
        return null
      }

      return {
        name,
        description,
        location
      }
    } catch (error) {
      hilog.error(0x0000, 'SkillService', `Failed to parse skill: ${error}`)
      return null
    }
  }

  private validateSkillName(name: string): boolean {
    if (name.length < 1 || name.length > 64) {
      return false
    }
    
    const validNamePattern = new RegExp('^[a-z0-9]+(-[a-z0-9]+)*$')
    return validNamePattern.test(name)
  }

  async getSkill(name: string): Promise<SkillInfo | undefined> {
    if (!SkillService.initialized) {
      await this.initialize()
    }
    return SkillService.skills.get(name)
  }

  async getAllSkills(): Promise<SkillInfo[]> {
    if (!SkillService.initialized) {
      await this.initialize()
    }
    return Array.from(SkillService.skills.values())
  }

  async getSkillContent(name: string): Promise<string | null> {
    const skill = await this.getSkill(name)
    if (!skill) {
      return null
    }

    try {
      return await this.readFileContent(skill.location)
    } catch (error) {
      hilog.error(0x0000, 'SkillService', `Failed to read skill content: ${error}`)
      return null
    }
  }

  static clear(): void {
    SkillService.skills.clear()
    SkillService.initialized = false
  }
}

import hilog from '@ohos.hilog'
import { SkillService, SkillInfo } from '../services/SkillService'
import { ToolInfo, ToolParameters, ToolContext, ToolParameterSchema } from '../framework/tool'
import common from '@ohos.app.ability.common'

export class SkillTool {
  private skillService: SkillService

  constructor(context: common.UIAbilityContext) {
    this.skillService = new SkillService(context)
  }

  async getInfo(): Promise<ToolInfo> {
    await this.skillService.initialize()
    const skills = await this.skillService.getAllSkills()

    const nameParam = new ToolParameterSchema()
    nameParam.type = 'string'
    nameParam.description = 'The skill identifier from available skills'
    nameParam.required = true

    const parameters = new Map<string, ToolParameterSchema>()
    parameters.set('name', nameParam)

    const description = this.buildDescription(skills)

    const self = this
    const toolInfo = new ToolInfo()
    toolInfo.name = 'skill'
    toolInfo.description = description
    toolInfo.parameters = parameters
    toolInfo.execute = async (params: ToolParameters, context: ToolContext): Promise<string> => {
      const name = params.skillName ?? ''

      if (name.trim() === '') {
        throw new Error('Skill name is required')
      }

      hilog.info(0x0000, 'SkillTool', `Loading skill: ${name}`)

      const skill = await self.skillService.getSkill(name)
      if (!skill) {
        const available = skills.map(s => s.name).join(', ')
        throw new Error(`Skill "${name}" not found. Available skills: ${available || 'none'}`)
      }

      const content = await self.skillService.getSkillContent(name)
      if (!content) {
        throw new Error(`Failed to load skill content: ${name}`)
      }

      const dirPath = skill.location.substring(0, skill.location.lastIndexOf('/'))
      
      const output = [
        `## Skill: ${skill.name}`,
        '',
        `**Base directory**: ${dirPath}`,
        '',
        content.trim()
      ].join('\n')

      return output
    }

    return toolInfo
  }

  private buildDescription(skills: SkillInfo[]): string {
    if (skills.length === 0) {
      return 'Load a skill to get detailed instructions for a specific task. No skills are currently available.'
    }

    const skillList = skills.map(skill => 
      `  <skill>\n    <name>${skill.name}</name>\n    <description>${skill.description}</description>\n  </skill>`
    ).join('\n')

    return [
      'Load a skill to get detailed instructions for a specific task.',
      'Skills provide specialized knowledge and step-by-step guidance.',
      'Use this when a task matches an available skill description.',
      'Only the skills listed here are available:',
      '<available_skills>',
      skillList,
      '</available_skills>'
    ].join(' ')
  }
}
